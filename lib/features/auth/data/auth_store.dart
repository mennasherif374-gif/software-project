import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

import '../../../core/services/local_store.dart';
import 'app_user.dart';

/// نتيجة محاولة تسجيل حساب جديد.
class SignUpOutcome {
  const SignUpOutcome.success(this.demoCode) : error = null;
  const SignUpOutcome.failure(this.error) : demoCode = null;

  final String? error;
  final String? demoCode;

  bool get isSuccess => error == null;
}

/// حالة الدخول والحساب.
///
/// **تجريبي**: الحسابات بتتحفظ على الجهاز بس (كلمة المرور متخزنة كـ hash
/// مع salt، مش نص صريح)، ومفيش سيرفر ولا بريد حقيقي. كود التحقق بيتولّد
/// محليًا وبيتعرض للمستخدم في الشاشة بدل ما يتبعت في إيميل.
class AuthStore extends ChangeNotifier {
  AuthStore._();

  static final AuthStore instance = AuthStore._();

  static const String _usersKey = 'daleel.users';
  static const String _sessionKey = 'daleel.session';
  static const String _onboardingKey = 'daleel.onboarding.seen';

  final Map<String, _Account> _accounts = <String, _Account>{};
  final Random _random = Random();

  AppUser? _currentUser;
  bool _onboardingSeen = false;
  bool _loaded = false;

  _PendingSignUp? _pending;

  AppUser? get currentUser => _currentUser;
  bool get isSignedIn => _currentUser != null;
  bool get onboardingSeen => _onboardingSeen;
  bool get isLoaded => _loaded;

  /// كود التحقق الحالي، معروض في شاشة التحقق لأن مفيش إيميل حقيقي.
  String? get pendingCode => _pending?.code;
  String? get pendingEmail => _pending?.email;

  Future<void> load() async {
    if (_loaded) return;

    _accounts.clear();
    final Map<String, dynamic>? users = LocalStore.instance.getJson(_usersKey);
    if (users != null) {
      users.forEach((String email, dynamic value) {
        if (value is Map<String, dynamic>) {
          _accounts[email] = _Account.fromJson(value);
        }
      });
    }

    _onboardingSeen = LocalStore.instance.getBool(_onboardingKey) ?? false;

    final Map<String, dynamic>? session =
        LocalStore.instance.getJson(_sessionKey);
    if (session != null) {
      final String? email = session['email'] as String?;
      final _Account? account = email == null ? null : _accounts[email];
      if (account != null) {
        _currentUser = account.toUser();
      }
    }

    _loaded = true;
    notifyListeners();
  }

  Future<void> markOnboardingSeen() async {
    if (_onboardingSeen) return;
    _onboardingSeen = true;
    await LocalStore.instance.setBool(_onboardingKey, true);
    notifyListeners();
  }

  Future<SignUpOutcome> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final String normalizedEmail = email.trim().toLowerCase();

    if (_accounts.containsKey(normalizedEmail)) {
      return const SignUpOutcome.failure(
        'يوجد حساب بالفعل بهذا البريد الإلكتروني',
      );
    }

    final String salt = _newSalt();
    _pending = _PendingSignUp(
      name: name.trim(),
      email: normalizedEmail,
      passwordHash: _hash(password, salt),
      salt: salt,
      code: _newCode(),
    );

    return SignUpOutcome.success(_pending!.code);
  }

  /// تأكيد كود التحقق وإنشاء الحساب.
  Future<String?> verifySignUpCode(String code) async {
    final _PendingSignUp? pending = _pending;

    if (pending == null) {
      return 'لا توجد عملية تسجيل جارية. ابدأ التسجيل من جديد.';
    }

    if (code != pending.code) {
      return 'رمز التحقق غير صحيح';
    }

    final _Account account = _Account(
      name: pending.name,
      email: pending.email,
      passwordHash: pending.passwordHash,
      salt: pending.salt,
      createdAt: DateTime.now(),
    );

    _accounts[pending.email] = account;
    _pending = null;
    _currentUser = account.toUser();

    await _persistAccounts();
    await _persistSession();
    notifyListeners();

    return null;
  }

  /// كود جديد لو المستخدم طلب إعادة الإرسال.
  String? regeneratePendingCode() {
    final _PendingSignUp? pending = _pending;
    if (pending == null) return null;

    pending.code = _newCode();
    notifyListeners();
    return pending.code;
  }

  /// تسجيل الدخول. بيرجّع رسالة خطأ أو null لو نجح.
  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    final String normalizedEmail = email.trim().toLowerCase();
    final _Account? account = _accounts[normalizedEmail];

    if (account == null) {
      return 'لا يوجد حساب بهذا البريد الإلكتروني. يمكنك إنشاء حساب جديد.';
    }

    if (_hash(password, account.salt) != account.passwordHash) {
      return 'كلمة المرور غير صحيحة';
    }

    _currentUser = account.toUser();
    await _persistSession();
    notifyListeners();
    return null;
  }

  Future<void> signOut() async {
    _currentUser = null;
    _pending = null;
    await LocalStore.instance.remove(_sessionKey);
    notifyListeners();
  }

  /// تعديل الاسم والبريد. بيرجّع رسالة خطأ أو null لو نجح.
  Future<String?> updateProfile({
    required String name,
    required String email,
  }) async {
    final AppUser? user = _currentUser;
    if (user == null) return 'لا يوجد مستخدم مسجل الدخول';

    final String normalizedEmail = email.trim().toLowerCase();
    final _Account? account = _accounts[user.email];

    if (account == null) return 'تعذّر العثور على الحساب';

    if (normalizedEmail != user.email &&
        _accounts.containsKey(normalizedEmail)) {
      return 'هذا البريد الإلكتروني مستخدم في حساب آخر';
    }

    final _Account updated = account.copyWith(
      name: name.trim(),
      email: normalizedEmail,
    );

    _accounts.remove(user.email);
    _accounts[normalizedEmail] = updated;
    _currentUser = updated.toUser();

    await _persistAccounts();
    await _persistSession();
    notifyListeners();
    return null;
  }

  /// بدء استعادة كلمة المرور. بيرجّع كود تجريبي، أو null لو مفيش حساب.
  String? requestPasswordReset(String email) {
    final String normalizedEmail = email.trim().toLowerCase();
    final _Account? account = _accounts[normalizedEmail];
    if (account == null) return null;

    final String code = _newCode();
    account.resetCode = code;
    notifyListeners();
    return code;
  }

  /// تعيين كلمة مرور جديدة بكود الاستعادة.
  Future<String?> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    final String normalizedEmail = email.trim().toLowerCase();
    final _Account? account = _accounts[normalizedEmail];

    if (account == null) return 'لا يوجد حساب بهذا البريد الإلكتروني';
    if (account.resetCode == null || account.resetCode != code) {
      return 'رمز الاستعادة غير صحيح';
    }

    account.resetCode = null;
    account.salt = _newSalt();
    account.passwordHash = _hash(newPassword, account.salt);

    if (_currentUser?.email == normalizedEmail) {
      _currentUser = account.toUser();
    }

    await _persistAccounts();
    notifyListeners();
    return null;
  }

  bool hasAccount(String email) =>
      _accounts.containsKey(email.trim().toLowerCase());

  Future<void> _persistAccounts() async {
    final Map<String, dynamic> data = <String, dynamic>{};
    _accounts.forEach((String email, _Account account) {
      data[email] = account.toJson();
    });
    await LocalStore.instance.setJson(_usersKey, data);
  }

  Future<void> _persistSession() async {
    final AppUser? user = _currentUser;
    if (user == null) {
      await LocalStore.instance.remove(_sessionKey);
      return;
    }
    await LocalStore.instance.setJson(_sessionKey, <String, dynamic>{
      'email': user.email,
    });
  }

  String _newSalt() {
    final List<int> bytes =
        List<int>.generate(16, (_) => _random.nextInt(256));
    return base64Url.encode(bytes);
  }

  String _newCode() => (_random.nextInt(900000) + 100000).toString();

  String _hash(String password, String salt) =>
      sha256.convert(utf8.encode('$salt::$password')).toString();

  @visibleForTesting
  void resetForTesting() {
    _accounts.clear();
    _pending = null;
    _currentUser = null;
    _onboardingSeen = false;
    _loaded = false;
    notifyListeners();
  }
}

class _PendingSignUp {
  _PendingSignUp({
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.salt,
    required this.code,
  });

  final String name;
  final String email;
  final String passwordHash;
  final String salt;
  String code;
}

class _Account {
  _Account({
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.salt,
    required this.createdAt,
    this.resetCode,
  });

  final String name;
  final String email;
  String passwordHash;
  String salt;
  final DateTime createdAt;
  String? resetCode;

  AppUser toUser() =>
      AppUser(name: name, email: email, createdAt: createdAt);

  _Account copyWith({String? name, String? email}) {
    return _Account(
      name: name ?? this.name,
      email: email ?? this.email,
      passwordHash: passwordHash,
      salt: salt,
      createdAt: createdAt,
      resetCode: resetCode,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'name': name,
      'email': email,
      'passwordHash': passwordHash,
      'salt': salt,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory _Account.fromJson(Map<String, dynamic> json) {
    return _Account(
      name: json['name'] as String,
      email: json['email'] as String,
      passwordHash: json['passwordHash'] as String,
      salt: json['salt'] as String,
      createdAt:
          DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
              DateTime.now(),
    );
  }
}
