import 'package:dio/dio.dart';

import '../storage/storage_providers.dart';

/// Attaches the bearer token and clears the session on 401.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor(this._tokenStorage, {this.onUnauthorized});

  final TokenStorage _tokenStorage;

  /// Called after the session is cleared due to a 401 (e.g. to redirect to login).
  final void Function()? onUnauthorized;

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _tokenStorage.readAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    // TODO(auth): attempt refresh-token flow before clearing the session.
    if (err.response?.statusCode == 401) {
      await _tokenStorage.clear();
      onUnauthorized?.call();
    }
    handler.next(err);
  }
}

