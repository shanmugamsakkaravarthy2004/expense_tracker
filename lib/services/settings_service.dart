import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const _themeKey = 'theme_mode';
  static const _currencyKey = 'currency';
  static const _remindersKey = 'reminders';
  static const _biometricKey = 'biometric';
  static const _nameKey = 'display_name';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<ThemeMode> themeMode() async {
    final value = (await _prefs).getString(_themeKey);
    return ThemeMode.values.where((mode) => mode.name == value).firstOrNull ??
        ThemeMode.system;
  }

  Future<String> currency() async =>
      (await _prefs).getString(_currencyKey) ?? '₹';
  Future<String> displayName() async =>
      (await _prefs).getString(_nameKey) ?? 'John';
  Future<bool> remindersEnabled() async =>
      (await _prefs).getBool(_remindersKey) ?? true;
  Future<bool> biometricEnabled() async =>
      (await _prefs).getBool(_biometricKey) ?? false;

  Future<void> setThemeMode(ThemeMode value) async =>
      (await _prefs).setString(_themeKey, value.name);
  Future<void> setCurrency(String value) async =>
      (await _prefs).setString(_currencyKey, value);
  Future<void> setDisplayName(String value) async =>
      (await _prefs).setString(_nameKey, value);
  Future<void> setRemindersEnabled(bool value) async =>
      (await _prefs).setBool(_remindersKey, value);
  Future<void> setBiometricEnabled(bool value) async =>
      (await _prefs).setBool(_biometricKey, value);
}
