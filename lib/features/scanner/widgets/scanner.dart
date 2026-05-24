import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:vehicle_inspection_final/widgets/buttons/base_button.dart';
import 'package:vehicle_inspection_final/widgets/snackbars/app_snackbar.dart';

class WDScanner extends StatefulWidget {
  const WDScanner({super.key});

  @override
  State<WDScanner> createState() => _WDScannerState();
}

class _WDScannerState extends State<WDScanner> {
  final MobileScannerController controller = MobileScannerController();
  bool isActive = false;

  Future<void> startScanner() async {
    controller.start();
    isActive = true;
    if (mounted) setState(() {});
  }

  stopScanner() {
    controller.stop();
    isActive = false;
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (!isActive) {
      return WDButton(
        onTap: startScanner,
        buttonType: ButtonTypes.iconButton,
        icon: const Icon(Icons.camera_alt, size: 42),
      );
    }

    return AspectRatio(
      aspectRatio: 16 / 9,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: MobileScanner(
          controller: controller,
          onDetect: (barcode) {
            WDSnackbar.showSuccess(
              context,
              message: barcode.barcodes.first.displayValue ?? '',
            );
            stopScanner();
          },
        ),
      ),
    );
  }
}
