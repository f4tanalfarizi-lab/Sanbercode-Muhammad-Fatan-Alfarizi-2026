import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'dio_exception.dart';

class DioClient {
  static const String baseUrl = 'https://dummyjson.com';

  final Dio _dio;

  DioClient({Dio? dio}) : _dio = dio ?? Dio() {
    _configureOptions();
    _configureInterceptors();
  }

  void _configureOptions() {
    _dio.options
      ..baseUrl = baseUrl
      ..connectTimeout = const Duration(seconds: 15)
      ..receiveTimeout = const Duration(seconds: 15)
      ..sendTimeout = const Duration(seconds: 15)
      ..headers = {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };
  }

  void _configureInterceptors() {
    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(
          request: true,
          requestHeader: false,
          requestBody: false,
          responseHeader: false,
          responseBody: false,
          error: true,
          logPrint: (object) => debugPrint('[DIO CLIENT] $object'),
        ),
      );
    }
  }

  Future<Response<T>> _request<T>(Future<Response<T>> Function() requestCall) async {
    try {
      return await requestCall();
    } catch (e) {
      throw ErrorHandler.handle(e).failure;
    }
  }

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) {
    return _request(() => _dio.get<T>(path, queryParameters: queryParameters));
  }

  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
  }) {
    return _request(
      () => _dio.post<T>(path, data: data, queryParameters: queryParameters),
    );
  }
}
