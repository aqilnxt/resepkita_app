import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Bonus C: pilihan tema gelap/terang yang tersimpan di SharedPreferences.
class ThemeService extends GetxService {
  static ThemeService get to => Get.find<ThemeService>();
  static const _key = 'is_dark_mode';

  late final SharedPreferences _prefs;
  final isDark = false.obs;

  ThemeMode get themeMode => isDark.value ? ThemeMode.dark : ThemeMode.light;

  Future<ThemeService> init() async {
    _prefs = await SharedPreferences.getInstance();
    isDark.value = _prefs.getBool(_key) ?? false;
    return this;
  }

  Future<void> toggle() async {
    isDark.toggle();
    Get.changeThemeMode(themeMode);
    await _prefs.setBool(_key, isDark.value);
  }
}
