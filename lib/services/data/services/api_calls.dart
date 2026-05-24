import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:vehicle_inspection_final/services/data/enums/enum_api_status.dart';
import 'package:vehicle_inspection_final/services/data/enums/enum_api_types.dart';
import 'package:vehicle_inspection_final/services/data/services/dio_interceptor.dart';
import 'package:vehicle_inspection_final/services/data/services/parse_service.dart';

typedef ApiResponse<T> = ({
  EnumApiStatus status,
  T? object,
  List<T>? list,
  String? error,
});

class ApiCalls {
  final DioClient dioClient = DioClient();

  Future<ApiResponse<T>> initApiCall<T>(
    EnumApiTypes apiType,
    String apiPath, {
      Map<String, dynamic>? queryParameters,
    dynamic data,
    Function(Map<String, dynamic>)? fromJson,
    void Function(num progress)? onReceiveProgress,
    void Function(num progress)? onSendProgress,
  }) async {
    final String url = apiPath;
    debugPrint('Initializing the API call for $url');

    // If data is not found in cache, make the raw API call
    List<dynamic> rawResponse = await makeApiCall(
      apiType,
      url,
      queryParameters: queryParameters,
      data: data,
      onReceiveProgress: onReceiveProgress,
      onSendProgress: onSendProgress,
    );

    debugPrint('Raw response: $rawResponse');

    final EnumApiStatus status = rawResponse[0] as EnumApiStatus;
    final dynamic payload = rawResponse.length > 1 ? rawResponse[1] : null;

    // If the API call fails, return the error
    if (status == EnumApiStatus.error) {
      debugPrint('API call failed');
      return (
        status: EnumApiStatus.error,
        object: null,
        list: null,
        error: payload?.toString() ?? 'Unknown error',
      );
    }

    debugPrint('API call successful');

    // If the API call is successful, return the converted data
    return await returnConvertedData(apiPath, payload, fromJson);
  }

  Future makeApiCall<T>(
    EnumApiTypes apiType,
    String url, {
    Map<String, dynamic>? queryParameters,
    dynamic data,
    void Function(num progress)? onReceiveProgress,
    void Function(num progress)? onSendProgress,
  }) async {
    switch (apiType) {
      case EnumApiTypes.get:
        return await get(
          url,
          queryParameters: queryParameters,
          data: data,
          onReceiveProgress: onReceiveProgress,
        );

      case EnumApiTypes.post:
        return await post(
          url,
          queryParameters: queryParameters,
          data: data,
          onReceiveProgress: onReceiveProgress,
          onSendProgress: onSendProgress,
        );
    }
  }

  Future<List<dynamic>> get(
    String url, {
    Map<String, dynamic>? queryParameters,
    dynamic data,
    void Function(num progress)? onReceiveProgress,
  }) async {
    try {
      final response = await dioClient.dio.get(
        url,
        queryParameters: queryParameters,
        data: data,
        onReceiveProgress: (count, total) {
          if (onReceiveProgress != null) {
            final num percent = total > 0 ? (count / total) * 100 : 0;
            onReceiveProgress(percent);
          } else {
            debugPrint('Downloading: $count of $total');
          }
        },
      );

      return [EnumApiStatus.success, response.data];
    } on DioException catch (e) {
      debugPrint('Error: ${e.response?.data}');
      String errorMessage = e.message ?? 'Unknown error';
      final data = e.response?.data;
      if (data != null) {
        if (data is Map) {
          final msg = data['message']?.toString();
          final err = data['error']?.toString();
          if (msg != null && err != null) {
            errorMessage = '$msg ($err)';
          } else {
            errorMessage = msg ?? err ?? data.toString();
          }
        } else {
          errorMessage = data.toString();
        }
      }
      return [EnumApiStatus.error, errorMessage];
    }
  }

  Future<List<dynamic>> post(
    String url, {
    Map<String, dynamic>? queryParameters,
    dynamic data,
    void Function(num progress)? onReceiveProgress,
    void Function(num progress)? onSendProgress,
  }) async {
    try {
      final response = await dioClient.dio.post(
        url,
        queryParameters: queryParameters,
        data: data,
        onSendProgress: (count, total) {
          if (onSendProgress != null) {
            final num percent = total > 0 ? (count / total) * 100 : 0;
            onSendProgress(percent);
          } else {
            debugPrint('Uploading: $count of $total');
          }
        },
        onReceiveProgress: (count, total) {
          if (onReceiveProgress != null) {
            final num percent = total > 0 ? (count / total) * 100 : 0;
            onReceiveProgress(percent);
          } else {
            debugPrint('Downloading: $count of $total');
          }
        },
      );

      return [EnumApiStatus.success, response.data];
    } on DioException catch (e) {
      debugPrint('Error: ${e.response?.data}');
      String errorMessage = e.message ?? 'Unknown error';
      final data = e.response?.data;
      if (data != null) {
        if (data is Map) {
          final msg = data['message']?.toString();
          final err = data['error']?.toString();
          if (msg != null && err != null) {
            errorMessage = '$msg ($err)';
          } else {
            errorMessage = msg ?? err ?? data.toString();
          }
        } else {
          errorMessage = data.toString();
        }
      }
      return [EnumApiStatus.error, errorMessage];
    }
  }

  Future<ApiResponse<T>> returnConvertedData<T>(
    String apiPath,
    dynamic payload,
    Function(Map<String, dynamic>)? fromJson,
  ) async {
    // If no parser provided, return raw success payload
    if (fromJson == null) {
      if (payload is List) {
        return (
          status: EnumApiStatus.success,
          object: null,
          list: payload.cast<T>(),
          error: null
        );
      }
      return (
        status: EnumApiStatus.success,
        object: payload as T?,
        list: null,
        error: null
      );
    }

    // Attempt to parse using provided parser
    try {
      if (payload is List) {
        final parsedList = ParseService().parseLists<T>(
          payload,
          (m) => fromJson(m) as T,
        );
        return (
          status: EnumApiStatus.success,
          object: null,
          list: parsedList,
          error: null,
        );
      } else if (payload is Map<String, dynamic>) {
        final parsedObject = fromJson(payload) as T;
        return (
          status: EnumApiStatus.success,
          object: parsedObject,
          list: null,
          error: null,
        );
      } else {
        return (
          status: EnumApiStatus.error,
          object: null,
          list: null,
          error: 'Unexpected response type'
        );
      }
    } catch (e) {
      return (
        status: EnumApiStatus.error,
        object: null,
        list: null,
        error: 'Parsing error: ${e.toString()}'
      );
    }
  }
}
