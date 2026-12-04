import 'dart:async';

import '../constants/app_config.dart';
import 'api_exception.dart';

/// Executes a Supabase [remoteCall] with a [timeout] and normalizes errors into [ApiException].
Future<T> runSupabaseCall<T>(
  Future<T> Function() remoteCall, {
  Duration timeout = AppConfig.receiveTimeout,
}) async {
  try {
    return await remoteCall().timeout(timeout);
  } on ApiException {
    rethrow;
  } catch (e) {
    throw ApiException.from(e);
  }
}
