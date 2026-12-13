import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// تخزين محلي بسيط فوق SharedPreferences.
///
/// لو التخزين مش متاح لأي سبب (منصة مش مدعومة، أو الاختبارات)، التطبيق
/// بيكمل شغل في الذاكرة بدل ما يقع.
class LocalStore {
  LocalStore._();

  static final LocalStore instance = LocalStore._();

  SharedPreferences? _prefs;

  bool get isReady => _prefs != null;

  Future<void> init() async {
    if (_prefs != null) return;
    try {
      _prefs = await SharedPreferences.getInstance();
    } catch (_) {
      _prefs = null;
    }
  }

  String? getString(String key) => _prefs?.getString(key);

  Future<void> setString(String key, String value) async {
    await _prefs?.setString(key, value);
  }

  Future<void> remove(String key) async {
    await _prefs?.remove(key);
  }

  bool? getBool(String key) => _prefs?.getBool(key);

  Future<void> setBool(String key, bool value) async {
    await _prefs?.setBool(key, value);
  }

  Map<String, dynamic>? getJson(String key) {
    final String? raw = _prefs?.getString(key);
    if (raw == null || raw.isEmpty) return null;

    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {
      return null;
    }

    return null;
  }

  List<dynamic>? getJsonList(String key) {
    final String? raw = _prefs?.getString(key);
    if (raw == null || raw.isEmpty) return null;

    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is List) return decoded;
    } catch (_) {
      return null;
    }

    return null;
  }

  Future<void> setJson(String key, Object? value) async {
    await _prefs?.setString(key, jsonEncode(value));
  }

  /// للاختبارات: تفريغ كل شيء.
  Future<void> clear() async {
    await _prefs?.clear();
  }

  /// للاختبارات: نسيان الـ instance عشان الاختبار الجاي يبدأ من تخزين نضيف.
  void resetForTesting() {
    _prefs = null;
  }
}
