import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/admin_entities.dart';

part 'admin_api_service.g.dart';

@Riverpod(keepAlive: true)
AdminApiService adminApiService(Ref ref) {
  final client = ref.watch(apiClientProvider);
  return AdminApiService(client);
}

class AdminApiService {
  final ApiClient _client;

  AdminApiService(this._client);

  Future<AdminSignalsList> listSignals({
    String? status,
    String? market,
    int limit = 30,
    int page = 1,
  }) async {
    final response = await _client.get('/admin/signals', queryParameters: {
      'status': ?status,
      'market': ?market,
      'limit': limit,
      'page': page,
    });

    return AdminSignalsList.fromJson(response.data);
  }

  Future<void> activateSignal(String signalId) async {
    await _client.post('/admin/signals/$signalId/activate');
  }

  Future<void> cancelSignal(String signalId) async {
    await _client.delete('/admin/signals/$signalId');
  }

  Future<List<AdminUserSummary>> listUsers({
    String? tier,
    String? search,
    int limit = 50,
  }) async {
    final response = await _client.get('/admin/users', queryParameters: {
      'tier': ?tier,
      'search': ?search,
      'limit': limit,
    });

    return (response.data as List)
        .map((e) => AdminUserSummary.fromJson(e))
        .toList();
  }

  Future<void> updateUserTier(String uid, String tier, String? expiresAt) async {
    await _client.patch('/admin/users/$uid/tier', body: {
      'tier': tier,
      'expiresAt': ?expiresAt,
    });
  }

  Future<DashboardStats> getDashboardStats() async {
    final response = await _client.get('/admin/signals/stats');
    return DashboardStats.fromJson(response.data);
  }
}
