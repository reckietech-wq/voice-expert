import 'package:flutter/material.dart';
import 'package:vehicle_inspection_final/features/vin/services/vin_service.dart';
import 'package:vehicle_inspection_final/features/vin/widgets/w_inspect_vin.dart';

class PageHome extends StatefulWidget {
  const PageHome({super.key});

  @override
  State<PageHome> createState() => _PageHomeState();
}

class _PageHomeState extends State<PageHome> {
  final VinService _vinService = VinService();

  @override
  void initState() {
    super.initState();
    _getVinIssues();
  }

  Future<void> _getVinIssues() async {
    await _vinService.getVinIssues();
  }

  @override
  Widget build(BuildContext context) {
    return const WDInspectVIN();
  }
}
  