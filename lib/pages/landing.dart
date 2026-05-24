import 'package:flutter/material.dart';
import 'package:vehicle_inspection_final/features/profile/services/profile_service.dart';
import 'package:vehicle_inspection_final/services/config/enum_assets.dart';
import 'package:vehicle_inspection_final/services/config/enum_colors.dart';
import 'package:vehicle_inspection_final/services/routes/enum_routes.dart';
import 'package:vehicle_inspection_final/widgets/labels/label_body.dart';

class PageLanding extends StatefulWidget {
  const PageLanding({super.key});

  @override
  State<PageLanding> createState() => _PageLandingState();
}

class _PageLandingState extends State<PageLanding> {
  final ProfileService _profileService = ProfileService();

  Future<void> _checkLogin() async {
    final user = await _profileService.checkLogin();
    if (!mounted) return;
    if ((user ?? '').isNotEmpty) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        EnumRoutes.home.path,
        (route) => false,
      );
    } else {
      Navigator.pushNamedAndRemoveUntil(
        context,
        EnumRoutes.login.path,
        (route) => false,
      );
    }
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.delayed(const Duration(seconds: 2));
      if (context.mounted) {
        _checkLogin();
      }
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: EnumColors.platinum.color,
        persistentFooterButtons: [
          WDLabelBody(
            label: 'poweredBy',
            useAutoSize: false,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 12,
                ),
          ),
        ],
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: WDLabelBody(
                  label: 'title',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              Image.asset(
                EnumAssets.background.path,
                color: EnumColors.darkBlue.color,
                fit: BoxFit.contain,
                alignment: Alignment.centerLeft,
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: LinearProgressIndicator(
                  color: EnumColors.darkBlue.color,
                  backgroundColor: EnumColors.moonstone.color,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
