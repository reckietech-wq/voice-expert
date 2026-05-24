import 'package:flutter/material.dart';
import 'package:vehicle_inspection_final/features/profile/models/m_token.dart';
import 'package:vehicle_inspection_final/main.dart';
import 'package:vehicle_inspection_final/services/config/enum_colors.dart';
import 'package:vehicle_inspection_final/services/data/enums/enum_api_status.dart';
import 'package:vehicle_inspection_final/services/data/enums/enum_api_types.dart';
import 'package:vehicle_inspection_final/services/data/enums/enum_apis.dart';
import 'package:vehicle_inspection_final/services/data/secure_storage/secure_storage_service.dart';
import 'package:vehicle_inspection_final/services/data/services/api_calls.dart';
import 'package:vehicle_inspection_final/services/routes/enum_routes.dart';
import 'package:vehicle_inspection_final/services/routes/navigation_services.dart';
import 'package:vehicle_inspection_final/widgets/dialogs/yes_no_box.dart';
import 'package:vehicle_inspection_final/widgets/labels/label_body.dart';
import 'package:vehicle_inspection_final/widgets/snackbars/app_snackbar.dart';

class ProfileService {
  // Basic function for login
  Future login(
    String user,
    String password,
    BuildContext context,
  ) async {
    final response = await ApiCalls().initApiCall<TokenModel>(
      EnumApiTypes.post,
      EnumApis.login.path,
      data: {
        'email': user,
        'password': password,
      },
      fromJson: (json) => TokenModel.fromJson(json),
    );

    if (response.status == EnumApiStatus.success && response.object != null) {
      await SecureStorageService().write(
        SecureStorageKeys.user.name,
        user,
      );
      await SecureStorageService().write(
        SecureStorageKeys.token.name,
        response.object!.token,
      );
      await SecureStorageService().write(
        SecureStorageKeys.refreshToken.name,
        response.object!.refreshToken,
      );
      if (context.mounted) {
        WDSnackbar.showLoginSuccess(context);
        Navigator.pushNamed(context, EnumRoutes.home.path);
      }
    } else {
      if (context.mounted) {
        WDSnackbar.showFailure(
          context,
          message: response.error ?? 'Login failed. Please try again.',
        );
      }
    }
  }

  // Basic function for logout
  Future logout(BuildContext context) async {
    bool check = await returnYesNoBox(
      context,
      'Logout',
      const SizedBox(),
      'Are you sure you want to logout?',
    );
    if (!check) return;

    await SecureStorageService().delete(SecureStorageKeys.user.name);
    await SecureStorageService().delete(SecureStorageKeys.token.name);
    await SecureStorageService().delete(SecureStorageKeys.refreshToken.name);
    if (context.mounted) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        EnumRoutes.login.path,
        (route) => false,
      );
    }
  }

  // Basic function for checking if user is logged in
  Future<String?> checkLogin() async {
    final token = await SecureStorageService().read(
      SecureStorageKeys.token.name,
    );
    final user = await SecureStorageService().read(
      SecureStorageKeys.user.name,
    );
    if (token.isNotEmpty && user.isNotEmpty) return user;
    return null;
  }

  Future getProfile() async {}

  // This method is only to be called from dio interceptor
  // When the access token has expired, we need to log out the user
  Future logOutDueToTokenExpired() async {
    await SecureStorageService().delete(SecureStorageKeys.user.name);
    await SecureStorageService().delete(SecureStorageKeys.token.name);
    await SecureStorageService().delete(SecureStorageKeys.refreshToken.name);
    globalScaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(
        backgroundColor: EnumColors.goldenGateBridge.color,
        content: const WDLabelBody(
          label: 'Logged out due to expired token. Please login again.',
          style: TextStyle(color: Colors.white, fontSize: 16),
        ),
      ),
    );
    await NavigationService.navigatorKey.currentState?.pushNamedAndRemoveUntil(
      EnumRoutes.login.path,
      (route) => false,
    );
  }

  // This method is only to be called from dio interceptor
  // When the access token has expired, we need to refresh it
  Future<bool> refreshToken() async {
    final refreshToken = await SecureStorageService().read(
      SecureStorageKeys.refreshToken.name,
    );

    final response = await ApiCalls().initApiCall(
      EnumApiTypes.post,
      EnumApis.refreshToken.path,
      data: {
        'refreshToken': refreshToken,
      },
      fromJson: (json) => TokenModel.fromJson(json),
    );

    if (response.status == EnumApiStatus.success && response.object != null) {
      await SecureStorageService().write(
        SecureStorageKeys.token.name,
        response.object!.token,
      );
      await SecureStorageService().write(
        SecureStorageKeys.refreshToken.name,
        response.object!.refreshToken,
      );
      return true;
    } else {
      return false;
    }
  }
}
