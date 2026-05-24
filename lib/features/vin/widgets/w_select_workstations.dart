import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:vehicle_inspection_final/features/record_audio/services/service_record_audio.dart';
import 'package:vehicle_inspection_final/features/vin/models/workstation_model.dart';
import 'package:vehicle_inspection_final/services/config/enum_colors.dart';
import 'package:vehicle_inspection_final/widgets/labels/label_body.dart';

class WDSelectWorkstations extends StatelessWidget {
  const WDSelectWorkstations({super.key, required this.recordAudio});
  final ServiceRecordAudio recordAudio;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16).copyWith(bottom: 0),
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: EnumColors.outline.color),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WDLabelBody(
            label: 'Workstation',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: EnumColors.onSurface.color,
                  fontWeight: FontWeight.w500,
                ),
            useAutoSize: false,
          ),
          const Gap(4),
          ListenableBuilder(
            listenable: recordAudio,
            builder: (context, child) {
              if (!recordAudio.isClassInitialized) {
                return const Center(child: SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)));
              }
              if (recordAudio.workstations.isEmpty) {
                return Text(
                  'No workstations found',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: EnumColors.error.color,
                      ),
                );
              }
              return DropdownButton<WorkstationModel>(
                menuMaxHeight: MediaQuery.of(context).size.height * 0.3,
                underline: const SizedBox(),
                borderRadius: BorderRadius.circular(8),
                value: recordAudio.selectedWorkstation,
                hint: Text(
                  'Select Workstation',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: EnumColors.onSurface.color.withOpacity(0.6),
                      ),
                ),
                isExpanded: true,
                items: recordAudio.workstations.map((value) {
                  return DropdownMenuItem<WorkstationModel>(
                    value: value,
                    child: Text(
                      value.label,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: EnumColors.onSurface.color,
                          ),
                    ),
                  );
                }).toList(),
                onChanged: (newValue) {
                  recordAudio.setWorkstation(newValue);
                },
              );
            },
          )
        ],
      ),
    );
  }
}
