import 'package:flutter/widgets.dart';

class NavigationService {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static NavigatorState get nav => navigatorKey.currentState!;
  static BuildContext get ctx => navigatorKey.currentContext!;

  static Future<T?> pushNamed<T extends Object?>(
    String route, {
    Object? arguments,
  }) {
    return nav.pushNamed<T>(route, arguments: arguments);
  }

  static Future<T?> push<T extends Object?>(Route<T> route) {
    return nav.push<T>(route);
  }

  static void pop<T extends Object?>([T? result]) {
    if (nav.canPop()) nav.pop<T>(result);
  }

  static Future<T?> replaceWithNamed<T extends Object?, TO extends Object?>(
    String route, {
    Object? arguments,
  }) {
    return nav.pushReplacementNamed<T, TO>(route, arguments: arguments);
  }

  static Future<T?> pushNamedAndRemoveUntil<T extends Object?>(
    String route,
    RoutePredicate predicate, {
    Object? arguments,
  }) {
    return nav.pushNamedAndRemoveUntil<T>(route, predicate,
        arguments: arguments);
  }

  static Future<T?> pushAndRemoveUntil<T extends Object?>(
    Route<T> route,
    RoutePredicate predicate,
  ) {
    return nav.pushAndRemoveUntil<T>(route, predicate);
  }

  static void popUntil(RoutePredicate predicate) {
    nav.popUntil(predicate);
  }
}
