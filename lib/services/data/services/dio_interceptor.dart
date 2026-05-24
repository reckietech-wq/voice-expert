import 'package:dio/dio.dart';
import 'package:vehicle_inspection_final/features/profile/services/profile_service.dart';
import 'package:vehicle_inspection_final/services/config/config_service.dart';
import 'package:vehicle_inspection_final/services/data/secure_storage/secure_storage_service.dart';

class DioClient {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: ConfigService().apiBaseLink,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
    ),
  );

  DioClient() {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final authToken = await SecureStorageService().read(
          SecureStorageKeys.token.name,
        );
        options.headers['Authorization'] = 'Bearer $authToken';
        if (options.data is! FormData) {
          options.headers['Content-Type'] = 'application/json';
        } else {
          // Explicitly remove Content-Type to let Dio set it to multipart/form-data with boundary
          options.headers.remove('Content-Type');
        }

        return handler.next(options);
      },
      onError: (error, handler) async {
        if (error.response?.data?['message'] == 'Token expired') {
          final result = await ProfileService().refreshToken();
          if (result) {
            final authToken = await SecureStorageService().read(
              SecureStorageKeys.token.name,
            );
            _dio.options.headers['Authorization'] = 'Bearer $authToken';
            _dio.options.headers['Content-Type'] = 'application/json';
            try {
              final response = await _dio.fetch(error.requestOptions);
              return handler.resolve(response);
            } catch (e) {
              return handler.next(e as DioException);
            }
          } else {
            await ProfileService().logOutDueToTokenExpired();
          }
        }
        return handler.next(error);
      },
      onResponse: (response, handler) {
        return handler.next(response);
      },
    ));
  }

  Dio get dio => _dio;
}
