import 'package:flutter/material.dart';
import 'package:vehicle_inspection_final/features/record_audio/services/service_record_audio.dart';
import 'package:vehicle_inspection_final/services/config/enum_colors.dart';

class WDShowSelectedValues extends StatelessWidget {
  const WDShowSelectedValues({super.key, required this.recordAudio});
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

        return SizedBox(
          width: double.infinity,
          child: RichText(
            text: TextSpan(
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: EnumColors.onSurface.color,
                  ),
              children: [
                TextSpan(
                  text: '${recordAudio.selectedWorkstation?.label}',
                ),
                const TextSpan(
                  text: ' | ',
                ),
                TextSpan(
                  text:
                      'Inspection Side: ${recordAudio.selectedInspectionSide}',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
