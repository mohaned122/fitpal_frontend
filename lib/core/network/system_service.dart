import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_client.dart';
import 'api_endpoints.dart';

class SystemService {
  final ApiClient _apiClient;

  SystemService(this._apiClient);

  Future<Map<String, dynamic>> checkRoot() async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>(ApiEndpoints.root);
    return response.data ?? {};
  }

  Future<Map<String, dynamic>> checkHealth() async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>(ApiEndpoints.health);
    return response.data ?? {};
  }

  Future<Map<String, dynamic>> getApiVersion() async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>(ApiEndpoints.apiVersion);
    return response.data ?? {};
  }
}

final systemServiceProvider = Provider<SystemService>((ref) {
  return SystemService(ref.watch(apiClientProvider));
});
