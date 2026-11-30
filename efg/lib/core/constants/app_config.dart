/// Environment configuration for the IUE Tech Club app.
///
/// Connected by default to the live `iue-tech-club` Supabase project (`eu-central-1`).
/// Override at build time if needed:
/// `flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`
abstract final class AppConfig {
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://umkuedurwrjdqmcakltv.supabase.co',
  );

  /// Publishable / Anon key for client-side access (protected by Postgres RLS).
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVta3VlZHVyd3JqZHFtY2FrbHR2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTUwMjU0NDQsImV4cCI6MjExMDYwMTQ0NH0.Jy6PedQBmT5V1JESqLi1b18I-sEHXK0eeQGkK8se9qA',
  );

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://umkuedurwrjdqmcakltv.supabase.co/rest/v1',
  );

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);

  /// When `false` (default), repositories read & write live data from Supabase.
  /// Pass `--dart-define=USE_MOCK_API=true` to use in-memory mock repositories.
  static const bool useMockApi = bool.fromEnvironment('USE_MOCK_API', defaultValue: false);
}
