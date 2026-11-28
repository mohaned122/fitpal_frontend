import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

class LocalStorageService {
  final SharedPreferences _prefs;
  final FlutterSecureStorage _secureStorage;

  LocalStorageService(this._prefs, this._secureStorage);

  Future<void> saveAuthSession({
    required String accessToken,
    String? refreshToken,
    required String userId,
    required String email,
    required String fullName,
  }) async {
    await _secureStorage.write(
      key: AppConstants.keyAuthToken,
      value: accessToken,
    );
    if (refreshToken != null && refreshToken.isNotEmpty) {
      await _secureStorage.write(
        key: AppConstants.keyRefreshToken,
        value: refreshToken,
      );
    }
    await _secureStorage.write(key: AppConstants.keyUserId, value: userId);
    await _secureStorage.write(key: AppConstants.keyUserEmail, value: email);
    await _secureStorage.write(key: AppConstants.keyUserName, value: fullName);
  }

  Future<void> saveRefreshedTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    await _secureStorage.write(
      key: AppConstants.keyAuthToken,
      value: accessToken,
    );
    if (refreshToken != null && refreshToken.isNotEmpty) {
      await _secureStorage.write(
        key: AppConstants.keyRefreshToken,
        value: refreshToken,
      );
    }
  }

  Future<String?> getAuthToken() =>
      _secureStorage.read(key: AppConstants.keyAuthToken);

  Future<String?> getRefreshToken() =>
      _secureStorage.read(key: AppConstants.keyRefreshToken);

  Future<String?> getUserId() =>
      _secureStorage.read(key: AppConstants.keyUserId);

  Future<String?> getUserEmail() =>
      _secureStorage.read(key: AppConstants.keyUserEmail);

  Future<String?> getUserName() =>
      _secureStorage.read(key: AppConstants.keyUserName);

  Future<void> deleteAuthToken() =>
      _secureStorage.delete(key: AppConstants.keyAuthToken);

  Future<void> deleteAuthSession() async {
    await _secureStorage.delete(key: AppConstants.keyAuthToken);
    await _secureStorage.delete(key: AppConstants.keyRefreshToken);
    await _secureStorage.delete(key: AppConstants.keyUserId);
    await _secureStorage.delete(key: AppConstants.keyUserEmail);
    await _secureStorage.delete(key: AppConstants.keyUserName);
  }

  Future<void> setBool(String key, bool value) async {
    await _prefs.setBool(key, value);
  }

  bool getBool(String key, {bool defaultValue = false}) {
    return _prefs.getBool(key) ?? defaultValue;
  }

  Future<void> setString(String key, String value) async {
    await _prefs.setString(key, value);
  }

  String? getString(String key) {
    return _prefs.getString(key);
  }
}
