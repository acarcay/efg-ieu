import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/application/auth_controller.dart';
import '../constants/app_config.dart';
import '../storage/storage_providers.dart';
import 'api_exception.dart';
import 'auth_interceptor.dart';

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: AppConfig.connectTimeout,
      receiveTimeout: AppConfig.receiveTimeout,
      headers: const {'Accept': 'application/json', 'Content-Type': 'application/json'},
    ),
  );

  dio.interceptors.add(
    AuthInterceptor(
      ref.watch(tokenStorageProvider),
      // Read lazily at call time to avoid a provider dependency cycle.
      onUnauthorized: () => ref.read(authControllerProvider.notifier).onSessionExpired(),
    ),
  );

  if (kDebugMode) {
    dio.interceptors.add(
      LogInterceptor(requestBody: true, responseBody: true, logPrint: (o) => debugPrint(o.toString())),
    );
  }

  ref.onDispose(dio.close);
  return dio;
});

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient(ref.watch(dioProvider)));

/// Thin wrapper over [Dio] that converts every failure into an [ApiException].
class ApiClient {
  ApiClient(this._dio);

  final Dio _dio;

  Future<T> get<T>(String path, {Map<String, dynamic>? query, CancelToken? cancelToken}) =>
      _guard(() => _dio.get<T>(path, queryParameters: query, cancelToken: cancelToken));

  Future<T> post<T>(String path, {Object? data, CancelToken? cancelToken}) =>
      _guard(() => _dio.post<T>(path, data: data, cancelToken: cancelToken));

  Future<T> put<T>(String path, {Object? data, CancelToken? cancelToken}) =>
      _guard(() => _dio.put<T>(path, data: data, cancelToken: cancelToken));

  Future<T> patch<T>(String path, {Object? data, CancelToken? cancelToken}) =>
      _guard(() => _dio.patch<T>(path, data: data, cancelToken: cancelToken));

  Future<T> delete<T>(String path, {Object? data, CancelToken? cancelToken}) =>
      _guard(() => _dio.delete<T>(path, data: data, cancelToken: cancelToken));

  Future<T> _guard<T>(Future<Response<T>> Function() request) async {
    try {
      final response = await request();
      return response.data as T;
    } catch (e) {
      throw ApiException.from(e);
    }
  }
}

