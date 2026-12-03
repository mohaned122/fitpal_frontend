import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../storage/local_storage_service.dart';

class ApiClient {
  final LocalStorageService _storage;
  late final Dio dio;
  late final Dio _refreshDio;
  Future<String?>? _refreshFuture;

  ApiClient({required LocalStorageService storage, String? baseUrl})
    : _storage = storage {
    final resolvedBaseUrl = baseUrl ?? AppConfig.apiBaseUrl;
    final options = BaseOptions(
      baseUrl: resolvedBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
    dio = Dio(options);
    _refreshDio = Dio(options);

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (request, handler) async {
          if (!_isPublicAuthRequest(request.path)) {
            final token = await _storage.getAuthToken();
            if (token != null && token.isNotEmpty) {
              request.headers['Authorization'] = 'Bearer $token';
            }
          }
          handler.next(request);
        },
        onError: (error, handler) async {
          final request = error.requestOptions;
          if (error.response?.statusCode != 401 ||
              _isPublicAuthRequest(request.path) ||
              request.extra['_authRetry'] == true) {
            handler.next(error);
            return;
          }

          final accessToken = await _refreshAccessToken();
          if (accessToken == null) {
            handler.next(error);
            return;
          }

          final retry = request.copyWith(
            headers: {
              ...request.headers,
              'Authorization': 'Bearer $accessToken',
            },
            extra: {...request.extra, '_authRetry': true},
          );
          try {
            handler.resolve(await dio.fetch<dynamic>(retry));
          } on DioException catch (retryError) {
            handler.next(retryError);
          }
        },
      ),
    );
  }

  bool _isPublicAuthRequest(String path) {
    final normalized = path.split('?').first.replaceFirst(RegExp(r'^/+'), '');
    return const {
      'auth/signup',
      'auth/login',
      'auth/refresh',
      'auth/recover',
    }.contains(normalized);
  }

  Future<String?> _refreshAccessToken() {
    return _refreshFuture ??= _performRefresh().whenComplete(() {
      _refreshFuture = null;
    });
  }

  Future<String?> _performRefresh() async {
    final refreshToken = await _storage.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return null;

    try {
      final response = await _refreshDio.post<Map<String, dynamic>>(
        'auth/refresh',
        data: {'refresh_token': refreshToken},
      );
      final session = response.data;
      final accessToken = session?['access_token'] as String?;
      if (accessToken == null || accessToken.isEmpty) return null;
      await _storage.saveRefreshedTokens(
        accessToken: accessToken,
        refreshToken: session?['refresh_token'] as String?,
      );
      return accessToken;
    } on DioException catch (error) {
      if (error.response?.statusCode == 401 ||
          error.response?.statusCode == 400) {
        await _storage.deleteAuthSession();
      }
      return null;
    }
  }
}

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(storage: ref.watch(localStorageServiceProvider));
});

final localStorageServiceProvider = Provider<LocalStorageService>((ref) {
  throw StateError(
    'LocalStorageService must be initialized before the app starts',
  );
});
