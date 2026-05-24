import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:vehicle_inspection_final/features/scanner/widgets/scanner.dart';
import 'package:vehicle_inspection_final/widgets/labels/label_body.dart';

class WDScanVin extends StatelessWidget {
  const WDScanVin({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(8),
      width: MediaQuery.of(context).size.width,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.grey,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.25),
            spreadRadius: 1,
            blurRadius: 2,
          ),
        ],
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          WDLabelBody(label: 'Scan VIN'),
          Gap(16),
          Flexible(child: WDScanner())
        ],
      ),
    );
  }
}
