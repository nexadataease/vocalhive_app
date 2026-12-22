import 'package:shared_preferences/shared_preferences.dart';

import '../constants/storage_keys.dart';

/// Where the auth tokens live between app launches.
abstract interface class TokenStorage {
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  });

  Future<String?> getAccessToken();

  Future<String?> getRefreshToken();

  Future<void> clear();
}

class TokenStorageImpl implements TokenStorage {
  const TokenStorageImpl(this._prefs);

  final SharedPreferences _prefs;

  @override
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    await _prefs.setString(StorageKeys.accessToken, accessToken);
    if (refreshToken != null) {
      await _prefs.setString(StorageKeys.refreshToken, refreshToken);
    }
  }

  @override
  Future<String?> getAccessToken() async =>
      _prefs.getString(StorageKeys.accessToken);

  @override
  Future<String?> getRefreshToken() async =>
      _prefs.getString(StorageKeys.refreshToken);

  @override
  Future<void> clear() async {
    await _prefs.remove(StorageKeys.accessToken);
    await _prefs.remove(StorageKeys.refreshToken);
  }
}
