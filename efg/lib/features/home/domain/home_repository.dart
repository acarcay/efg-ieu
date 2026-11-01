import 'home_dashboard_data.dart';

/// Contract for loading & updating Home Dashboard data.
abstract interface class HomeRepository {
  Future<HomeDashboardData> fetchDashboard();

  Future<void> toggleTaskCompletion({required String taskId, required bool isCompleted});
}

