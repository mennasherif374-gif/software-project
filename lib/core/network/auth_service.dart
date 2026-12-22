// ============================================================
//  auth_service.dart
//  تسجيل الدخول ب JWT وتخزين التوكن.
//  مكان الملف: lib/core/network/auth_service.dart
// ============================================================

import 'package:hive_flutter/hive_flutter.dart';

import 'api_client.dart';

/// بيانات الأدمن اللي راجعة من السيرفر (من غير أي حاجة سرية).
class AdminUser {
  const AdminUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  final String id;
  final String name;
  final String email;
  final String role;

  factory AdminUser.fromJson(Map<String, dynamic> json) => AdminUser(
    id: (json['id'] ?? '').toString(),
    name: (json['name'] ?? '').toString(),
    email: (json['email'] ?? '').toString(),
    role: (json['role'] ?? 'admin').toString(),
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'name': name,
    'email': email,
    'role': role,
  };
}

/// خدمة واحدة مشتركة في التطبيق كله.
class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  static const String _boxName = 'auth';
  static const String _tokenKey = 'token';
  static const String _adminKey = 'admin';

  /// العميل اللي بيستخدمه التطبيق كله، وبياخد التوكن من هنا تلقائي.
  late final ApiClient api = ApiClient(
    tokenProvider: () async => token,
    onUnauthorized: () async => logout(),
  );

  Box<dynamic>? _box;
  String? _token;
  AdminUser? _admin;

  String? get token => _token;
  AdminUser? get admin => _admin;
  bool get isLoggedIn => _token != null && _token!.isNotEmpty;

  /// بتتنادى مرة واحدة في أول التطبيق (أو أول استخدام).
  Future<void> init() async {
    if (_box != null) return;
    _box = await Hive.openBox<dynamic>(_boxName);
    _token = _box!.get(_tokenKey) as String?;
    final rawAdmin = _box!.get(_adminKey);
    if (rawAdmin is Map) {
      _admin = AdminUser.fromJson(Map<String, dynamic>.from(rawAdmin));
    }
  }

  /// بتسجّل الدخول وبتحفظ التوكن على الجهاز عشان
  /// المستخدم ما يسجّلش دخول كل مرة يفتح التطبيق.
  ///
  /// [تعديل] persist: بقى ليها معنى. لو false (يعني "تذكرني" مش متعلمة)
  /// التوكن بيفضل في الذاكرة بس ومش بيتحفظ على الجهاز، فأول ما التطبيق
  /// يقفل ويفتح تاني هيطلب دخول. قبل كده كان بيتحفظ دايمًا.
  Future<AdminUser> login({
    required String email,
    required String password,
    bool persist = true,
  }) async {
    await init();

    final json = await api.post(
      '/api/auth/login',
      body: <String, dynamic>{'email': email.trim(), 'password': password},
    );

    _token = json['token'] as String?;
    if (_token == null || _token!.isEmpty) {
      throw ApiException(500, 'NO_TOKEN', 'السيرفر مرجّعش توكن');
    }

    final adminJson = json['admin'];
    if (adminJson is Map) {
      _admin = AdminUser.fromJson(Map<String, dynamic>.from(adminJson));
    }

    // [تعديل] حماية من كراش null لو السيرفر رجّع توكن من غير بيانات الأدمن.
    final admin = _admin;
    if (admin == null) {
      throw ApiException(500, 'NO_ADMIN', 'السيرفر مرجّعش بيانات الأدمن');
    }

    if (persist) {
      await _box!.put(_tokenKey, _token);
      await _box!.put(_adminKey, admin.toJson());
    }
    return admin;
  }

  Future<void> logout() async {
    _token = null;
    _admin = null;
    await _box?.delete(_tokenKey);
    await _box?.delete(_adminKey);
  }

  /// بتتأكد إن التوكن لسه شغال (مثلاً بعد ما التطبيق يقفل ويفتح).
  /// لو السيرفر رد 401، ApiClient بينادي logout تلقائي.
  Future<bool> verifyToken() async {
    await init();
    if (!isLoggedIn) return false;
    try {
      final json = await api.get('/api/auth/me');
      final adminJson = json['admin'];
      if (adminJson is Map) {
        _admin = AdminUser.fromJson(Map<String, dynamic>.from(adminJson));
        await _box?.put(_adminKey, _admin!.toJson());
      }
      return true;
    } on ApiException catch (e) {
      if (e.isNetworkError) return true; // مفيش نت مش معناها إن التوكن باظ
      return false;
    }
  }
}
