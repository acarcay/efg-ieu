/// Environment configuration.
///
/// Override at build time:
/// `flutter run --dart-define=API_BASE_URL=https://api.example.com`
abstract final class AppConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8080/api/v1',
  );

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);

  /// Use in-memory mock repositories until the backend is available.
  /// `flutter run --dart-define=USE_MOCK_API=false` to hit the real API.
  static const bool useMockApi = bool.fromEnvironment('USE_MOCK_API', defaultValue: true);
}

