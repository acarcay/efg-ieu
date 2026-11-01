import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_config.dart';
import '../../../core/network/dio_client.dart';
import '../domain/home_dashboard_data.dart';
import '../domain/home_repository.dart';
import 'mock_home_repository.dart';

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  if (AppConfig.useMockApi) return MockHomeRepository();
  return RemoteHomeRepository(ref.watch(apiClientProvider));
});

/// REST implementation for the Home Dashboard.
///
/// Expected endpoints:
/// - `GET   /dashboard`              → `HomeDashboardData`
/// - `PATCH /tasks/:taskId/complete` → `{isCompleted: bool}`
class RemoteHomeRepository implements HomeRepository {
  RemoteHomeRepository(this._api);

  final ApiClient _api;

  @override
  Future<HomeDashboardData> fetchDashboard() async {
    final json = await _api.get<Map<String, dynamic>>('/dashboard');
    return HomeDashboardData.fromJson(json);
  }

  @override
  Future<void> toggleTaskCompletion({required String taskId, required bool isCompleted}) =>
      _api.patch<void>('/tasks/$taskId/complete', data: {'isCompleted': isCompleted});
}

