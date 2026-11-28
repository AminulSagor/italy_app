import 'dart:async';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService extends GetxService {
  static const Duration _operationTimeout = Duration(seconds: 5);
  late SharedPreferences _prefs;

  Future<StorageService> init() async {
    _prefs = await SharedPreferences.getInstance().timeout(
      const Duration(seconds: 10),
    );
    return this;
  }

  static const String _firstTimeUserKey = 'isFirstTimeUser';
  static const String _isLoggedInKey = 'isLoggedIn';
  static const String _legacyAuthTokenKey = 'authToken';
  static const String _appLocaleKey = 'appLocale';

  bool get isFirstTimeUser => _prefs.getBool(_firstTimeUserKey) ?? true;

  Future<void> setFirstTimeUser(bool value) async {
    await _prefs.setBool(_firstTimeUserKey, value).timeout(_operationTimeout);
  }

  bool get isLoggedIn => _prefs.getBool(_isLoggedInKey) ?? false;

  Future<void> setLoggedInData([String? _]) async {
    await _prefs.setBool(_isLoggedInKey, true).timeout(_operationTimeout);
    await _prefs.remove(_legacyAuthTokenKey).timeout(_operationTimeout);
  }

  Future<void> clearLoggedInData() async {
    await _prefs.setBool(_isLoggedInKey, false).timeout(_operationTimeout);
    await _prefs.remove(_legacyAuthTokenKey).timeout(_operationTimeout);
  }

  String? get savedAppLocale => _prefs.getString(_appLocaleKey);

  Future<void> saveAppLocale(String localeLabel) async {
    await _prefs
        .setString(_appLocaleKey, localeLabel)
        .timeout(_operationTimeout);
  }

  Future<void> clearAppLocale() async {
    await _prefs.remove(_appLocaleKey).timeout(_operationTimeout);
  }

  String? readString(String key) {
    return _prefs.getString(key);
  }

  Future<void> writeString(String key, String value) async {
    await _prefs.setString(key, value).timeout(_operationTimeout);
  }

  Future<void> remove(String key) async {
    await _prefs.remove(key).timeout(_operationTimeout);
  }
}
