import 'package:flutter/material.dart';
import 'package:vehicle_inspection_final/pages/home.dart';
import 'package:vehicle_inspection_final/pages/landing.dart';
import 'package:vehicle_inspection_final/pages/login.dart';
import 'package:vehicle_inspection_final/services/routes/enum_routes.dart';

Map<String, Widget Function(BuildContext)> routes = <String, WidgetBuilder>{
  EnumRoutes.landing.path: (context) => const PageLanding(),
  EnumRoutes.login.path: (context) => const PageLogin(),
  EnumRoutes.home.path: (context) => const PageHome(),
};
