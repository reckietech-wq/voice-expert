import 'package:flutter_secure_storage/flutter_secure_storage.dart';

enum SecureStorageKeys {
  token,
  user,
  refreshToken,
  cachedWorkstations, // Added for caching
}

class SecureStorageService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  write(String key, String value) async {
    await _storage.write(key: key, value: value);
  }

  Future<String> read(String key) async {
    return await _storage.read(key: key) ?? '';
  }

  delete(String key) async {
    await _storage.delete(key: key);
  }
}
