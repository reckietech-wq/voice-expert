import 'package:flutter/material.dart';
import 'package:vehicle_inspection_final/features/record_audio/services/service_record_audio.dart';
import 'package:vehicle_inspection_final/features/vin/widgets/w_select_inspection_side.dart';
import 'package:vehicle_inspection_final/features/vin/widgets/w_select_workstations.dart';
import 'package:vehicle_inspection_final/services/config/enum_colors.dart';
import 'package:vehicle_inspection_final/widgets/buttons/base_button.dart';
import 'package:vehicle_inspection_final/widgets/dialogs/alert_box.dart';

class WDSettings extends StatelessWidget {
  const WDSettings({super.key, required this.recordAudio});
  final ServiceRecordAudio recordAudio;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: recordAudio,
      builder: (context, child) {
        if (recordAudio.selectedInspectionSide == null ||
            recordAudio.selectedWorkstation == null) {
          return const SizedBox();
        }

        return WDButton(
          onTap: () async {
            await returnAlertBox(
              context,
              'Settings',
              Column(
                children: [
                  WDSelectWorkstations(recordAudio: recordAudio),
                  WDSelectInspectionSide(recordAudio: recordAudio),
                ],
              ),
            );
          },
          buttonType: ButtonTypes.iconButton,
          icon: Icon(
            Icons.settings,
            color: EnumColors.primary.color,
          ),
        );
      },
    );
  }
}
