import 'dart:async';

/// Runs [remoteCall] with a [timeout] and falls back to [fallbackCall]
/// if the remote backend is unreachable, paused, or times out.
Future<T> withSupabaseFallback<T>(
  Future<T> Function() remoteCall,
  Future<T> Function() fallbackCall, {
  Duration timeout = const Duration(seconds: 4),
}) async {
  try {
    return await remoteCall().timeout(timeout);
  } catch (_) {
    return fallbackCall();
  }
}
