import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:vehicle_inspection_final/features/record_audio/services/service_record_audio.dart';
import 'package:vehicle_inspection_final/services/config/enum_colors.dart';
import 'package:vehicle_inspection_final/widgets/labels/label_body.dart';

class WDSelectInspectionSide extends StatelessWidget {
  const WDSelectInspectionSide({super.key, required this.recordAudio});
  final ServiceRecordAudio recordAudio;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      margin: const EdgeInsets.all(16).copyWith(bottom: 0),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: EnumColors.outline.color),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WDLabelBody(
            label: 'Inspection Side',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: EnumColors.onSurface.color,
                  fontWeight: FontWeight.w500,
                ),
            useAutoSize: false,
          ),
          const Gap(8),
          ListenableBuilder(
            listenable: recordAudio,
            builder: (context, child) {
              return Row(
                children: [
                  Expanded(
                    child: RadioListTile<String>(
                      title: Text(
                        'LHS',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: EnumColors.onSurface.color,
                            ),
                      ),
                      value: 'LHS',
                      groupValue: recordAudio.selectedInspectionSide,
                      onChanged: (String? value) {
                        recordAudio.setInspectionSide(value);
                      },
                      activeColor: EnumColors.primary.color,
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<String>(
                      title: Text(
                        'RHS',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: EnumColors.onSurface.color,
                            ),
                      ),
                      value: 'RHS',
                      groupValue: recordAudio.selectedInspectionSide,
                      onChanged: (String? value) {
                        recordAudio.setInspectionSide(value);
                      },
                      activeColor: EnumColors.primary.color,
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
