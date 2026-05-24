import 'dart:async';

import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:newlandscanner/newlandscanner.dart';
import 'package:vehicle_inspection_final/features/record_audio/enums/enum_recording_status.dart';
import 'package:vehicle_inspection_final/features/record_audio/services/service_record_audio.dart';
import 'package:chewie_audio/chewie_audio.dart';
import 'package:vehicle_inspection_final/features/vin/services/vin_service.dart';
import 'package:vehicle_inspection_final/features/vin/widgets/w_select_inspection_side.dart';
import 'package:vehicle_inspection_final/features/vin/widgets/w_select_workstations.dart';
import 'package:vehicle_inspection_final/features/vin/widgets/w_show_selected_values.dart';
import 'package:vehicle_inspection_final/services/config/enum_colors.dart';
import 'package:vehicle_inspection_final/widgets/buttons/base_button.dart';
import 'package:vehicle_inspection_final/features/vin/widgets/settings_dialog.dart';
import 'package:vehicle_inspection_final/widgets/forms/input.dart';
import 'package:vehicle_inspection_final/widgets/labels/label_body.dart';
import 'package:vehicle_inspection_final/widgets/scaffolds/post_login/scaffold.dart';

class WDInspectVIN extends StatefulWidget {
  const WDInspectVIN({super.key});

  @override
  State<WDInspectVIN> createState() => _WDInspectVINState();
}

class _WDInspectVINState extends State<WDInspectVIN> {
  final recordAudio = ServiceRecordAudio();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await recordAudio.initClass(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return WDPostLoginScaffold(
      resizeToAvoidBottomInset: true,
      widgets: [WDSettings(recordAudio: recordAudio)],
      body: SizedBox(
        height: MediaQuery.of(context).size.height,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Align(
              alignment: Alignment.topCenter,
              child: WDInspectionVinContainer(
                recordAudio: recordAudio,
                child: WDInspectMainBody(recordAudio: recordAudio),
              ),
            ),
            WDInspectBottomDrawer(recordAudio: recordAudio)
          ],
        ),
      ),
      // bottomNavigationBar: ,
    );
  }
}

class WDInspectionVinContainer extends StatelessWidget {
  const WDInspectionVinContainer({
    super.key,
    required this.child,
    required this.recordAudio,
  });
  final Widget child;
  final ServiceRecordAudio recordAudio;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        WDShowSelectedValues(recordAudio: recordAudio),
        const Gap(4),
        Container(
          width: MediaQuery.of(context).size.width,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.blueGrey, width: 0.5),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                EnumColors.primary.color.withOpacity(0.1),
                EnumColors.secondary.color.withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: child,
        ),
      ],
    );
  }
}

class WDInspectBottomDrawer extends StatefulWidget {
  const WDInspectBottomDrawer({super.key, required this.recordAudio});
  final ServiceRecordAudio recordAudio;

  @override
  State<WDInspectBottomDrawer> createState() => _WDInspectBottomDrawerState();
}

class _WDInspectBottomDrawerState extends State<WDInspectBottomDrawer> {
  final service = VinService();
  final formKey = GlobalKey<FormState>();
  StreamSubscription? _scannerSubscription;

  void _dismissKeyboard() {
    FocusScope.of(context).unfocus();
  }

  Future<void> _inspectVin() async {
    _dismissKeyboard();

    if (!formKey.currentState!.validate()) {
      return;
    }

    if (!widget.recordAudio.canStartInspection) {
      return;
    }

    await widget.recordAudio.initRecording(context);
  }

  Future<void> _submitInspection() async {
    _dismissKeyboard();

    await widget.recordAudio.submitRecording(
      widget.recordAudio.vin.text,
      widget.recordAudio.filePath,
      context,
    );
    
    if (widget.recordAudio.recordingStatus == EnumRecordingStatus.recordingUploaded &&
        mounted) {
      await widget.recordAudio.deleteRecording();
    }
    
    setState(() {});
  }

  @override
  void initState() {
    _scannerSubscription = Newlandscanner.listenForBarcodes.listen((event) async {
      if (event.barcodeData.isNotEmpty && mounted) {
        widget.recordAudio.vin.text = event.barcodeData;
        setState(() {});

        await widget.recordAudio.initRecording(context);
      }
    });

    super.initState();
  }

  @override
  void dispose() {
    _scannerSubscription?.cancel();
    widget.recordAudio.disposeClass();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.recordAudio,
      builder: (context, child) {
        if (widget.recordAudio.selectedInspectionSide == null ||
            widget.recordAudio.selectedWorkstation == null) {
          return const SizedBox();
        }

        // Calculate bottom padding to account for the floating drawer
        final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
        final bottomPadding = keyboardHeight > 0 ? keyboardHeight + 16.0 : 16.0;

        return Container(
          width: MediaQuery.of(context).size.width,
          height: 220,
          padding: EdgeInsets.fromLTRB(16, 12, 16, bottomPadding),
          decoration: BoxDecoration(
            color: EnumColors.background.color,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(8),
              topRight: Radius.circular(8),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: EnumColors.outline.color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              const Gap(16),

              Form(
                key: formKey,
                child: WDInputField(
                  label: 'Vehicle VIN',
                  onChanged: (value) => widget.recordAudio.vin.text = value,
                  hintText: 'Enter VIN number',
                  controller: widget.recordAudio.vin,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'VIN is required';
                    }
                    if (!RegExp(r'^[a-zA-Z0-9]+$').hasMatch(value)) {
                      return 'special characters not allowed';
                    }
                    return null;
                  },
                  padding: const EdgeInsets.symmetric(vertical: 4),
                ),
              ),

              const Gap(16),

              _buildActionButtons(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildActionButtons() {
    switch (widget.recordAudio.recordingStatus) {
      case EnumRecordingStatus.yetToStart:
        return SizedBox(
          width: double.infinity,
          child: WDButton(
            label: 'Start Inspection',
            icon: const Icon(Icons.play_circle_outline, color: Colors.white),
            onTap: widget.recordAudio.canStartInspection
                ? () async => await _inspectVin()
                : () async {}, // Empty function for disabled state
            buttonType: ButtonTypes.button,
            color: widget.recordAudio.canStartInspection
                ? EnumColors.secondary.color
                : EnumColors.outline.color,
            padding: const EdgeInsets.all(0),
          ),
        );

      case EnumRecordingStatus.recording:
      case EnumRecordingStatus.recordingResumed:
        return SizedBox(
          width: double.infinity,
          child: WDButton(
            label: 'End Inspection',
            icon: const Icon(Icons.stop_circle_outlined, color: Colors.white),
            onTap: () async {
              _dismissKeyboard();
              await widget.recordAudio.stopRecording();
            },
            buttonType: ButtonTypes.button,
            color: EnumColors.warning.color,
            padding: const EdgeInsets.all(0),
          ),
        );

      case EnumRecordingStatus.recordingPaused:
        return SizedBox(
          width: double.infinity,
          child: WDButton(
            label: 'Resume Inspection',
            icon: const Icon(Icons.play_circle_outline, color: Colors.white),
            onTap: () async {
              _dismissKeyboard();
              await widget.recordAudio.resumeRecording();
            },
            buttonType: ButtonTypes.button,
            color: EnumColors.secondary.color,
            padding: const EdgeInsets.all(0),
          ),
        );

      case EnumRecordingStatus.recordingEnded:
        return Row(
          children: [
            Expanded(
              child: WDButton(
                label: 'Submit',
                icon:
                    const Icon(Icons.check_circle_outline, color: Colors.white),
                onTap: () async => await _submitInspection(),
                buttonType: ButtonTypes.button,
                color: EnumColors.success.color,
                padding: const EdgeInsets.all(0),
              ),
            ),
            const Gap(16),
            Expanded(
              child: WDButton(
                label: 'Reset',
                icon: const Icon(Icons.refresh_outlined, color: Colors.white),
                onTap: () async {
                  _dismissKeyboard();
                  await widget.recordAudio.deleteRecording();
                },
                buttonType: ButtonTypes.button,
                color: EnumColors.error.color,
                padding: const EdgeInsets.all(0),
              ),
            ),
          ],
        );

      case EnumRecordingStatus.recordingCancelled:
        return SizedBox(
          width: double.infinity,
          child: WDButton(
            label: 'Start New Inspection',
            icon: const Icon(Icons.play_circle_outline, color: Colors.white),
            onTap: () async => await _inspectVin(),
            buttonType: ButtonTypes.button,
            color: EnumColors.secondary.color,
            padding: const EdgeInsets.all(0),
          ),
        );

      case EnumRecordingStatus.uploadingRecording:
        return SizedBox(
          width: double.infinity,
          child: WDButton(
            label: 'Uploading...',
            icon: const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
            onTap: () async {},
            buttonType: ButtonTypes.button,
            color: EnumColors.primary.color,
            padding: const EdgeInsets.all(0),
          ),
        );

      case EnumRecordingStatus.recordingUploaded:
        return SizedBox(
          width: double.infinity,
          child: WDButton(
            label: 'Upload Complete',
            icon: const Icon(Icons.check_circle, color: Colors.white),
            onTap: () async {
              _dismissKeyboard();
              await widget.recordAudio.deleteRecording();
            },
            buttonType: ButtonTypes.button,
            color: EnumColors.success.color,
            padding: const EdgeInsets.all(0),
          ),
        );

      case EnumRecordingStatus.recordingUploadFailed:
        return Row(
          children: [
            Expanded(
              child: WDButton(
                label: 'Retry Upload',
                icon: const Icon(Icons.refresh, color: Colors.white),
                onTap: () async => await _submitInspection(),
                buttonType: ButtonTypes.button,
                color: EnumColors.warning.color,
                padding: const EdgeInsets.all(0),
              ),
            ),
            const Gap(16),
            Expanded(
              child: WDButton(
                label: 'Cancel',
                icon: const Icon(Icons.close, color: Colors.white),
                onTap: () async {
                  _dismissKeyboard();
                  await widget.recordAudio.deleteRecording();
                },
                buttonType: ButtonTypes.button,
                color: EnumColors.error.color,
                padding: const EdgeInsets.all(0),
              ),
            ),
          ],
        );
    }
  }
}

class WDInspectMainBody extends StatelessWidget {
  const WDInspectMainBody({super.key, required this.recordAudio});
  final ServiceRecordAudio recordAudio;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: recordAudio,
      builder: (context, child) {
        if (recordAudio.selectedInspectionSide == null ||
            recordAudio.selectedWorkstation == null) {
          return Column(
            children: [
              WDSelectWorkstations(recordAudio: recordAudio),
              const Gap(16),
              WDSelectInspectionSide(recordAudio: recordAudio),
              const Gap(16),
            ],
          );
        }

        return Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Gap(16),
            // Status Icon
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: _getStatusColor().withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _getStatusColor().withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: Icon(
                _getStatusIcon(),
                size: 50,
                color: _getStatusColor(),
              ),
            ),

            const Gap(16),

            // Display message card
            ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: 100,
                maxHeight: 200,
              ),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      _getStatusColor().withOpacity(0.1),
                      _getStatusColor().withOpacity(0.05),
                    ],
                  ),
                  border: Border.all(
                    color: _getStatusColor().withOpacity(1),
                    width: 0.5,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: WDLabelBody(
                  label: recordAudio.displayMessage(),
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: _getStatusColor(),
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ),
            const Gap(16),
            if (recordAudio.chewieAudioController != null &&
                (recordAudio.recordingStatus ==
                        EnumRecordingStatus.recordingEnded ||
                    recordAudio.recordingStatus ==
                        EnumRecordingStatus.recordingUploaded))
              SizedBox(
                width: 300,
                child: ChewieAudio(
                  controller: recordAudio.chewieAudioController!,
                ),
              ),
          ],
        );
      },
    );
  }

  Color _getStatusColor() {
    switch (recordAudio.recordingStatus) {
      case EnumRecordingStatus.yetToStart:
      case EnumRecordingStatus.recordingCancelled:
        return EnumColors.secondary.color;
      case EnumRecordingStatus.recording:
      case EnumRecordingStatus.recordingResumed:
        return EnumColors.warning.color;
      case EnumRecordingStatus.recordingPaused:
        return EnumColors.accent.color;
      case EnumRecordingStatus.recordingEnded:
      case EnumRecordingStatus.recordingUploaded:
        return EnumColors.success.color;
      case EnumRecordingStatus.uploadingRecording:
        return EnumColors.primary.color;
      case EnumRecordingStatus.recordingUploadFailed:
        return EnumColors.error.color;
    }
  }

  IconData _getStatusIcon() {
    switch (recordAudio.recordingStatus) {
      case EnumRecordingStatus.yetToStart:
      case EnumRecordingStatus.recordingCancelled:
        return Icons.play_circle_outline;
      case EnumRecordingStatus.recording:
      case EnumRecordingStatus.recordingResumed:
        return Icons.radio_button_checked;
      case EnumRecordingStatus.recordingPaused:
        return Icons.pause_circle_outline;
      case EnumRecordingStatus.recordingEnded:
        return Icons.check_circle_outline;
      case EnumRecordingStatus.uploadingRecording:
        return Icons.cloud_upload_outlined;
      case EnumRecordingStatus.recordingUploaded:
        return Icons.cloud_done_outlined;
      case EnumRecordingStatus.recordingUploadFailed:
        return Icons.error_outline;
    }
  }
}
