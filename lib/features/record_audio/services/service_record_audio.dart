import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie_audio/chewie_audio.dart';

import 'package:vosk_flutter/vosk_flutter.dart';

import 'package:flutter/services.dart';

import 'dart:convert';
import 'package:vehicle_inspection_final/services/data/secure_storage/secure_storage_service.dart';

import '../../vin/models/workstation_model.dart';
import '../../vin/services/vin_service.dart';
import '../enums/enum_recording_status.dart';

class ServiceRecordAudio extends ChangeNotifier {
  static const platform = MethodChannel('audio_channel');

  final record = AudioRecorder();
  final service = VinService();
  final _audioPlayer = AudioPlayer();

  TextEditingController vin = TextEditingController();

  String tempFilePath = '';
  String _tempPath = '';
  String _filePath = '';
  String get filePath => _filePath;

  EnumRecordingStatus _recordingStatus = EnumRecordingStatus.yetToStart;
  EnumRecordingStatus get recordingStatus => _recordingStatus;

  static const List<String> inspectionSideOptions = ['LHS', 'RHS'];

  /// 🔑 IMPORTANT:
  /// Workstation is kept dynamic to match YOUR project structure
  WorkstationModel? _selectedWorkstation;
  List<WorkstationModel> workstations = [];
  String? _selectedInspectionSide;

  WorkstationModel? get selectedWorkstation => _selectedWorkstation;
  String? get selectedInspectionSide => _selectedInspectionSide;

  void setWorkstation(WorkstationModel? workstation) {
    _selectedWorkstation = workstation;
    notifyListeners();
  }

  void setInspectionSide(String? inspectionSide) {
    if (inspectionSide != null &&
        inspectionSideOptions.contains(inspectionSide)) {
      _selectedInspectionSide = inspectionSide;
      notifyListeners();
    }
  }

  bool get canStartInspection =>
      _selectedWorkstation != null && _selectedInspectionSide != null;

  bool _isClassInitialized = false;
  bool get isClassInitialized => _isClassInitialized;

  bool _isStoppingRecording = false;
  bool _isRecordingActive = false;
  bool _voskBusy = false;
  DateTime? _recordingStartTime;

  StreamSubscription? _speechSubscription;

  // WAV file writing state
  IOSink? _fileSink;
  int _pcmBytesWritten = 0;

  VideoPlayerController? videoPlayerController;
  ChewieAudioController? chewieAudioController;

  // -------------------- VOSK --------------------

  final _vosk = VoskFlutterPlugin.instance();
  Model? _model;
  Recognizer? _recognizer;

  Future<void> initClass(BuildContext context) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final recordingsDir = Directory('${docsDir.path}/recordings');
    if (!recordingsDir.existsSync()) {
      recordingsDir.createSync(recursive: true);
    }
    tempFilePath = '${recordingsDir.path}/';

    // Parallelize initialization tasks
    // Group 1: Tasks that don't depend on network
    final localSetup = Future.wait([
      initVosk(),
      _initBluetooth(),
      _loadCachedWorkstations(), // Load from cache immediately
    ]);

    // Group 2: Network fetch (can happen in background)
    _fetchWorkstations();

    await localSetup;

    _isClassInitialized = true;
    notifyListeners();
  }

  Future<void> _initBluetooth() async {
    // Request Bluetooth Connect permission for Android 12+
    if (Platform.isAndroid) {
      if (await Permission.bluetoothConnect.request().isGranted) {
        debugPrint("Bluetooth Connect permission granted");
      } else {
        debugPrint("Bluetooth Connect permission denied");
      }
    }

    // Invoke native Bluetooth microphone switch
    try {
      await platform.invokeMethod('switchToBluetoothMic');
    } on PlatformException catch (e) {
      debugPrint("Failed to switch to Bluetooth mic: '${e.message}'.");
    }
  }

  Future<void> _loadCachedWorkstations() async {
    try {
      final cachedData = await SecureStorageService().read(
        SecureStorageKeys.cachedWorkstations.name,
      );
      if (cachedData.isNotEmpty) {
        final List<dynamic> jsonList = jsonDecode(cachedData);
        workstations = jsonList
            .map((e) => WorkstationModel.fromJson(e as Map<String, dynamic>))
            .toList();
        debugPrint('Loaded ${workstations.length} workstations from cache.');
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Failed to load cached workstations: $e');
    }
  }

  Future<void> _fetchWorkstations() async {
    try {
      final freshWorkstations = await service.getAllWorkstations();
      if (freshWorkstations.isNotEmpty) {
        workstations = freshWorkstations;
        debugPrint('Successfully fetched ${workstations.length} workstations from API.');

        // Update cache
        try {
          final jsonList = workstations.map((e) => e.toJson()).toList();
          await SecureStorageService().write(
            SecureStorageKeys.cachedWorkstations.name,
            jsonEncode(jsonList),
          );
        } catch (e) {
          debugPrint('Failed to cache workstations: $e');
        }

        notifyListeners();
      } else {
         debugPrint('Warning: API returned empty list, keeping existing data.');
      }
    } catch (e) {
      debugPrint('Failed to fetch workstations from API: $e');
    }
  }

  Future<void> initVosk() async {
    try {
      final modelPath = await ModelLoader().loadFromAssets(
        'assets/models/vosk-model-small-en-in-0.4.zip',
      );

      _model = await _vosk.createModel(modelPath);

      _recognizer = await _vosk.createRecognizer(
        model: _model!,
        sampleRate: 16000,
        grammar: ['submit', '[unk]'],
      );
      // Audio is fed directly to _recognizer from the recording stream,
      // eliminating the dual-microphone conflict with SpeechService.
    } catch (e) {
      debugPrint('Vosk init failed: $e');
    }
  }

  // ------------------------------------------------

  Future<void> _playBeepSound() async {
    try {
      await _audioPlayer.play(AssetSource('sounds/beep.mp3'));
    } catch (_) {}
  }

  Future<void> initRecording(BuildContext context) async {
    debugPrint('initRecording called. Current status: $_recordingStatus');
    if (_isRecordingActive || _recognizer == null) {
      debugPrint('initRecording skipped: _isRecordingActive=$_isRecordingActive, _recognizer=${_recognizer != null}');
      return;
    }

    final fileName = 'audio_${DateTime.now().millisecondsSinceEpoch}.wav';
    _tempPath = '$tempFilePath$fileName';

    await _speechSubscription?.cancel();

    if (await Permission.microphone.request().isGranted) {
      try {
        // Play beep before recording starts to avoid capturing it in the audio file
        await _playBeepSound();

        // Wait for the beep to finish before starting to record
        await Future.delayed(const Duration(milliseconds: 500));

        // Reset Vosk recognizer to clear stale state from any previous session
        await _recognizer!.reset();

        // Open WAV file and write a placeholder header (updated with correct
        // byte counts once recording stops)
        _fileSink = File(_tempPath).openWrite();
        _pcmBytesWritten = 0;
        _writeWavHeader(_fileSink!);

        // Start stream recording with raw PCM16 — a single mic source used
        // for both file writing and Vosk recognition, avoiding the conflict
        // that occurred when SpeechService opened a second AudioRecord.
        final audioStream = await record.startStream(
          const RecordConfig(
            encoder: AudioEncoder.pcm16bits,
            sampleRate: 16000,
            numChannels: 1,
          ),
        );

        _isRecordingActive = true;
        _recordingStatus = EnumRecordingStatus.recording;
        _recordingStartTime = DateTime.now();
        notifyListeners();

        // File writing and Vosk run independently:
        //   • _fileSink.add() is synchronous — every chunk is always written.
        //   • Vosk runs async but is guarded by _voskBusy so calls never
        //     overlap. Chunks that arrive while Vosk is busy are written to
        //     file but skipped for recognition (acceptable — the word "submit"
        //     spans several chunks; at least one will be processed).
        //   • Only FINAL results (key "text") trigger stop. Partial results
        //     (key "partial") are unstable mid-word guesses and caused false
        //     triggers; they are intentionally ignored here.
        _voskBusy = false;
        _speechSubscription = audioStream.listen(
          (bytes) {
            if (!_isRecordingActive) return;

            // Always write PCM to file — never blocked by Vosk.
            _fileSink?.add(bytes);
            _pcmBytesWritten += bytes.length;

            // Feed chunk to Vosk only if not already processing one.
            if (_voskBusy) return;
            _voskBusy = true;
            _feedToVosk(bytes, context);
          },
          onError: (e) => debugPrint('Audio stream error: $e'),
        );
      } catch (e) {
        debugPrint('Failed to start recording: $e');
        await _fileSink?.close();
        _fileSink = null;
        _isRecordingActive = false;
        _recordingStatus = EnumRecordingStatus.yetToStart;
        notifyListeners();
      }
    }
  }

  // Feeds one audio chunk to Vosk and acts on the final result.
  // Called fire-and-forget from the stream listener; _voskBusy prevents overlap.
  Future<void> _feedToVosk(Uint8List bytes, BuildContext context) async {
    try {
      final accepted = await _recognizer!.acceptWaveformBytes(bytes);
      // accepted == true means Vosk has a silence-delimited final result ready.
      if (accepted && _isRecordingActive) {
        final resultStr = await _recognizer!.getResult();
        await _processRecognizerResult(resultStr, context);
      }
      // Partial results are deliberately not fetched here — they change
      // constantly mid-speech and would cause false "submit" triggers.
    } catch (e) {
      debugPrint('Vosk error: $e');
    } finally {
      _voskBusy = false;
    }
  }

  Future<void> _processRecognizerResult(
      String resultStr, BuildContext context) async {
    try {
      final Map<String, dynamic> result = jsonDecode(resultStr);

      // Only act on final results (key "text"). Partial results (key "partial")
      // are never passed here — they caused spurious triggers mid-recording.
      if (!result.containsKey('text')) return;
      final String recognizedText =
          (result['text'] as String).trim().toLowerCase();

      debugPrint('Vosk final result: "$recognizedText"');

      if (recognizedText.isEmpty || recognizedText == '[unk]') return;

      // Grace period: ignore any result within 3 s of recording start.
      if (_recordingStartTime != null &&
          DateTime.now().difference(_recordingStartTime!).inMilliseconds <
              3000) {
        debugPrint(
            'Ignoring voice command during grace period: $recognizedText');
        return;
      }

      if (recognizedText.contains('submit') && !_isStoppingRecording) {
        debugPrint('Stopping recording via voice command: "$recognizedText"');
        await stopRecording();
        if (context.mounted) {
          await submitRecording(vin.text, _filePath, context);
          if (_recordingStatus == EnumRecordingStatus.recordingUploaded &&
              context.mounted) {
            await deleteRecording();
          }
        }
      }
    } catch (e) {
      debugPrint('Error decoding speech result: $e');
    }
  }

  /// Writes a 44-byte WAV header with placeholder sizes.
  /// Call [_updateWavHeader] after recording to fill in the correct values.
  void _writeWavHeader(IOSink sink) {
    final header = ByteData(44);

    // RIFF chunk descriptor
    header.setUint8(0,  0x52); // 'R'
    header.setUint8(1,  0x49); // 'I'
    header.setUint8(2,  0x46); // 'F'
    header.setUint8(3,  0x46); // 'F'
    header.setUint32(4, 0, Endian.little); // file size placeholder

    header.setUint8(8,  0x57); // 'W'
    header.setUint8(9,  0x41); // 'A'
    header.setUint8(10, 0x56); // 'V'
    header.setUint8(11, 0x45); // 'E'

    // fmt sub-chunk
    header.setUint8(12, 0x66); // 'f'
    header.setUint8(13, 0x6D); // 'm'
    header.setUint8(14, 0x74); // 't'
    header.setUint8(15, 0x20); // ' '
    header.setUint32(16, 16, Endian.little);    // PCM sub-chunk size
    header.setUint16(20, 1,  Endian.little);    // audio format = PCM
    header.setUint16(22, 1,  Endian.little);    // channels = 1 (mono)
    header.setUint32(24, 16000, Endian.little); // sample rate
    header.setUint32(28, 32000, Endian.little); // byte rate = 16000*1*2
    header.setUint16(32, 2,  Endian.little);    // block align = 1*2
    header.setUint16(34, 16, Endian.little);    // bits per sample

    // data sub-chunk
    header.setUint8(36, 0x64); // 'd'
    header.setUint8(37, 0x61); // 'a'
    header.setUint8(38, 0x74); // 't'
    header.setUint8(39, 0x61); // 'a'
    header.setUint32(40, 0, Endian.little); // data size placeholder

    sink.add(header.buffer.asUint8List());
  }

  /// Patches the RIFF and data chunk sizes in the WAV header in-place.
  void _updateWavHeader(String filePath, int pcmBytes) {
    try {
      final file = File(filePath);
      if (!file.existsSync()) return;

      final bytes = file.readAsBytesSync();
      if (bytes.length < 44) return;

      final bd = ByteData.view(bytes.buffer);
      bd.setUint32(4,  bytes.length - 8, Endian.little); // RIFF chunk size
      bd.setUint32(40, pcmBytes,          Endian.little); // data chunk size

      file.writeAsBytesSync(bytes);
    } catch (e) {
      debugPrint('Failed to update WAV header: $e');
    }
  }

  Future<void> stopRecording() async {
    if (_isStoppingRecording || !_isRecordingActive) return;
    _isStoppingRecording = true;

    await _speechSubscription?.cancel();
    _speechSubscription = null;
    _voskBusy = false;

    await record.stop();

    // Flush buffered PCM bytes and close the file before patching the header
    await _fileSink?.flush();
    await _fileSink?.close();
    _fileSink = null;

    if (_pcmBytesWritten > 0) {
      _updateWavHeader(_tempPath, _pcmBytesWritten);
    }

    await _playBeepSound();

    _isRecordingActive = false;
    _filePath = _tempPath;
    _tempPath = '';

    _recordingStatus = EnumRecordingStatus.recordingEnded;

    if (_filePath.isNotEmpty && File(_filePath).existsSync()) {
      videoPlayerController = VideoPlayerController.file(File(_filePath));
      chewieAudioController = ChewieAudioController(
        videoPlayerController: videoPlayerController!,
      );
    }

    notifyListeners();
    _isStoppingRecording = false;
  }

  String _uploadErrorMessage = '';
  String get uploadErrorMessage => _uploadErrorMessage;

  Future<void> submitRecording(
      String vin, String filePath, BuildContext context) async {
    _recordingStatus = EnumRecordingStatus.uploadingRecording;
    notifyListeners();

    final result = await service.uploadVINInspection(
      vin,
      filePath,
      context,
      workstation: _selectedWorkstation?.id.toString(),
      inspectionSide: _selectedInspectionSide,
    );

    if (result == null) {
      _recordingStatus = EnumRecordingStatus.recordingUploaded;
      _uploadErrorMessage = '';
    } else {
      _recordingStatus = EnumRecordingStatus.recordingUploadFailed;
      _uploadErrorMessage = result;
    }

    notifyListeners();
  }

  Future<void> pauseRecording() async {
    await record.pause();
    _recordingStatus = EnumRecordingStatus.recordingPaused;
    notifyListeners();
  }

  Future<void> resumeRecording() async {
    await record.resume();
    _recordingStatus = EnumRecordingStatus.recordingResumed;
    notifyListeners();
  }

  Future<void> deleteRecording() async {
    if (_filePath.isNotEmpty && File(_filePath).existsSync()) {
      await File(_filePath).delete();
    }

    _filePath = '';
    _tempPath = '';
    _recordingStatus = EnumRecordingStatus.yetToStart;
    vin.clear();
    notifyListeners();
  }

  /// ✅ REQUIRED BY UI
  String displayMessage() {
    if (!canStartInspection &&
        _recordingStatus == EnumRecordingStatus.yetToStart) {
      return 'Please select workstation and inspection side before starting inspection';
    }

      switch (_recordingStatus) {
      case EnumRecordingStatus.uploadingRecording:
        return 'uploadingRecording';
      case EnumRecordingStatus.recordingUploaded:
        return 'inspectionSubmittedSuccessfully';
      case EnumRecordingStatus.recordingUploadFailed:
        return _uploadErrorMessage.isNotEmpty ? _uploadErrorMessage : 'inspectionFailedToSubmit';
      case EnumRecordingStatus.recording:
        return 'Once you have completed the inspection either press the "End Inspection" button or speak "Submit"';
      case EnumRecordingStatus.recordingEnded:
        return 'Press the "Submit Inspection" button to submit the inspection';
      case EnumRecordingStatus.yetToStart:
      default:
        return 'Scan a vehicle to inspect it or manually input the VIN to start inspection';
    }
  }

  Future<void> disposeClass() async {
    await _speechSubscription?.cancel();
    await _fileSink?.close();
    await _recognizer?.dispose();
    _model?.dispose();

    await record.dispose();
    await _audioPlayer.dispose();

    videoPlayerController?.dispose();
    chewieAudioController?.dispose();
  }
}
