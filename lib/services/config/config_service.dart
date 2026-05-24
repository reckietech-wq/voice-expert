import 'package:vehicle_inspection_final/env/env.dart';
import 'package:vehicle_inspection_final/services/data/secure_storage/secure_storage_service.dart';

class ConfigService {
  static String? _overrideBaseUrl;
  static const String _key = 'apiBasePath';

  static Future<void> loadOverride() async {
    final url = await SecureStorageService().read(_key);
    if (url.isNotEmpty) {
      _overrideBaseUrl = url;
    }
  }

  String get apiBaseLink => (_overrideBaseUrl?.isNotEmpty == true)
      ? _overrideBaseUrl!
      : Env.apiBasePath;

  Future<void> setApiBasePath(String url) async {
    await SecureStorageService().write(_key, url);
    _overrideBaseUrl = url;
  }

  Future<void> resetApiBasePath() async {
    await SecureStorageService().delete(_key);
    _overrideBaseUrl = null;
  }
}
