/// Route paths & names. Use these instead of raw strings.
abstract final class AppRoutes {
  // Auth
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';

  /// Routes reachable without a session.
  static const Set<String> public = {login, register, forgotPassword};

  // Shell branches
  static const String home = '/home';
  static const String tasks = '/tasks';
  static const String teams = '/teams';
  static const String announcements = '/announcements';
  static const String profile = '/profile';

  // Nested (relative to their branch)
  static const String taskDetail = ':taskId'; // /tasks/:taskId
  static const String teamDetail = ':teamId'; // /teams/:teamId

  // Full-screen (outside the shell)
  static const String calendar = '/calendar';
  static const String notifications = '/notifications';

  static String taskDetailPath(String id) => '$tasks/$id';
  static String teamDetailPath(String id) => '$teams/$id';
}

