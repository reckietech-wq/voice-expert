import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:vehicle_inspection_final/features/vin/models/workstation_model.dart';
import 'package:vehicle_inspection_final/services/data/enums/enum_api_status.dart';
import 'package:vehicle_inspection_final/services/data/enums/enum_api_types.dart';
import 'package:vehicle_inspection_final/services/data/enums/enum_apis.dart';
import 'package:vehicle_inspection_final/services/data/services/api_calls.dart';
import 'package:vehicle_inspection_final/widgets/snackbars/app_snackbar.dart';

class VinService {
  Future<List<WorkstationModel>> getAllWorkstations() async {
    final response = await ApiCalls().initApiCall(
      EnumApiTypes.get,
      EnumApis.getWorkstations.path,
    );

    debugPrint('Workstation API response status: ${response.status}');
    if (response.list != null) {
      debugPrint('Workstation API returned list of size: ${response.list!.length}');
    } else {
      debugPrint('Workstation API response object: ${response.object}');
    }

    if (response.status == EnumApiStatus.success) {
      if (response.list != null) {
        return response.list!
            .map((e) => WorkstationModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else if (response.object != null) {
        // Handle case where list is wrapped in an object
        if (response.object is List) {
          return (response.object as List)
              .map((e) => WorkstationModel.fromJson(e as Map<String, dynamic>))
              .toList();
        } else if (response.object is Map) {
          final map = response.object as Map<String, dynamic>;
          // Check common keys for list data
          final listData = map['data'] ?? map['list'] ?? map['workstations'];
          if (listData != null && listData is List) {
            return listData
                .map((e) => WorkstationModel.fromJson(e as Map<String, dynamic>))
                .toList();
          }
        }
      }
    }
    return [];
  }

  Future<void> getVinIssues() async {
    await ApiCalls().initApiCall(
      EnumApiTypes.get,
      EnumApis.getVinIssues.path,
    );
  }

  Future<String?> uploadVINInspection(
    String vin,
    String filePath,
    BuildContext context, {
    String? workstation,
    String? inspectionSide,
  }) async {
    try {
      final file = File(filePath);
      if (!file.existsSync()) {
        return 'Audio file not found at path: $filePath';
      }
      if (await file.length() == 0) {
        return 'Audio file is empty (0 bytes)';
      }

      final filename = p.basename(filePath);
      final workstationId = workstation ?? '2';
      debugPrint('Uploading inspection for VIN: $vin, Workstation: $workstationId, Side: $inspectionSide');
      
      final formData = FormData();
      formData.fields.add(MapEntry('vinNumber', vin));
      formData.fields.add(MapEntry('workstationId', workstationId));
      formData.fields.add(MapEntry('view', inspectionSide == 'LHS' ? 'LEFT' : 'RIGHT'));
      
      formData.files.add(MapEntry(
        'descriptionAudio',
        await MultipartFile.fromFile(
          filePath,
          filename: filename.endsWith('.wav') ? filename : '$filename.wav',
        ),
      ));

      debugPrint('FormData fields: ${formData.fields}');
      debugPrint('FormData files: ${formData.files}');

      final response = await ApiCalls().initApiCall(
        EnumApiTypes.post,
        EnumApis.createInspection.path,
        data: formData,
        onSendProgress: (p) {
          debugPrint('Upload progress: ${p.toStringAsFixed(2)}%');
        },
      );

      if (context.mounted) {
        if (response.status == EnumApiStatus.success) {
          WDSnackbar.showSuccess(
            context,
            message: 'Inspection submitted successfully',
          );
          return null; // Success (no error)
        } else {
          final err = response.error ?? 'Unknown Server Error';
          WDSnackbar.showFailure(
            context,
            message: err,
          );
          return err;
        }
      }
      return 'Context not mounted';
    } catch (e) {
      return 'Exception: $e';
    }
  }
}
