import 'package:dio/dio.dart';

import '../constants/app_strings.dart';

/// Typed failure returned by the network layer. UI should only depend on this.
sealed class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  /// Maps any thrown object (usually a [DioException]) to an [ApiException].
  factory ApiException.from(Object error) {
    if (error is ApiException) return error;
    if (error is! DioException) return UnknownException(AppStrings.errorGeneric);

    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout =>
        const TimeoutException(),
      DioExceptionType.connectionError => const NetworkException(),
      DioExceptionType.cancel => const CancelledException(),
      DioExceptionType.badResponse => _fromResponse(error.response),
      _ => UnknownException(AppStrings.errorGeneric),
    };
  }

  static ApiException _fromResponse(Response<dynamic>? response) {
    final status = response?.statusCode;
    final data = response?.data;
    final serverMessage = data is Map<String, dynamic> ? data['message'] as String? : null;

    return switch (status) {
      401 => const UnauthorizedException(),
      403 => ServerException(serverMessage ?? 'Bu işlem için yetkiniz yok.', statusCode: 403),
      404 => ServerException(serverMessage ?? 'Kayıt bulunamadı.', statusCode: 404),
      422 || 400 => ValidationException(serverMessage ?? 'Gönderilen bilgiler geçersiz.', statusCode: status),
      _ => ServerException(serverMessage ?? AppStrings.errorGeneric, statusCode: status),
    };
  }

  @override
  String toString() => '$runtimeType($statusCode): $message';
}

final class NetworkException extends ApiException {
  const NetworkException() : super(AppStrings.errorNetwork);
}

final class TimeoutException extends ApiException {
  const TimeoutException() : super(AppStrings.errorTimeout);
}

final class UnauthorizedException extends ApiException {
  const UnauthorizedException() : super(AppStrings.errorUnauthorized, statusCode: 401);
}

final class ValidationException extends ApiException {
  const ValidationException(super.message, {super.statusCode});
}

final class ServerException extends ApiException {
  const ServerException(super.message, {super.statusCode});
}

final class CancelledException extends ApiException {
  const CancelledException() : super('İstek iptal edildi.');
}

final class UnknownException extends ApiException {
  const UnknownException(super.message);
}

