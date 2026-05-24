import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:vehicle_inspection_final/services/routes/enum_routes.dart';
import 'package:vehicle_inspection_final/services/routes/navigation_services.dart';
import 'package:vehicle_inspection_final/services/routes/route_map.dart';
import 'package:vehicle_inspection_final/services/theme/base_theme.dart';
import 'package:vehicle_inspection_final/services/config/config_service.dart';

final globalScaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize easy localization
  await EasyLocalization.ensureInitialized();
  await ConfigService.loadOverride();
  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en', 'US'), Locale('hi', 'IN')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en', 'US'),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      scaffoldMessengerKey: globalScaffoldMessengerKey,
      navigatorKey: NavigationService.navigatorKey,
      theme: baseTheme,
      title: 'Flutter Demo',
      initialRoute: EnumRoutes.landing.path,
      routes: routes,
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
    );
  }
}
