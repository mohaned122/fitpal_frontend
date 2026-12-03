import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_client.dart';
import 'api_endpoints.dart';

class AdminService {
  final ApiClient _apiClient;

  AdminService(this._apiClient);

  Future<Map<String, dynamic>> uploadDocument(String filePath, String fileName) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath, filename: fileName),
    });
    final response = await _apiClient.dio.post<Map<String, dynamic>>(
      ApiEndpoints.adminDocuments,
      data: formData,
    );
    return response.data ?? {};
  }
}

final adminServiceProvider = Provider<AdminService>((ref) {
  return AdminService(ref.watch(apiClientProvider));
});
