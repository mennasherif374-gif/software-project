// ============================================================
//  api_client.dart
//  عميل HTTP بسيط: بيبعت الـ JWT مع كل طلب، وبيحوّل أي خطأ
//  لاستثناء واحد اسمه ApiException عشان الشاشات تتعامل معاه.
//  مكان الملف في المشروع: lib/core/network/api_client.dart
// ============================================================

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// إعدادات الاتصال بالسيرفر.
class NetworkConfig {
  NetworkConfig._();

  /// عنوان السيرفر. بيتغيّر من غير ما تلمسي الكود عن طريق:
  ///   flutter run --dart-define=API_BASE_URL=https://daleel-api.onrender.com
  ///
  /// القيم المتوقعة أثناء التطوير:
  ///   محاكي أندرويد  ->  http://10.0.2.2:4000   (10.0.2.2 = localhost بتاع الجهاز)
  ///   محاكي iOS/الويب ->  http://localhost:4000
  ///   موبايل حقيقي    ->  http://192.168.1.x:4000  (IP اللابتوب على نفس الواي فاي)
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:4000',
  );
}

/// كل خطأ بيوصل من الشبكة بيتحوّل للشكل ده،
/// عشان الشاشة تعرض رسالة عربية مفهومة بدل ما تقع.
class ApiException implements Exception {
  ApiException(this.statusCode, this.code, this.message);

  /// كود HTTP، أو 0 لو المشكلة في الشبكة نفسها (مفيش نت / السيرفر مقفول).
  final int statusCode;

  /// كود داخلي من السيرفر زي OUT_OF_STOCK أو UNAUTHORIZED.
  final String code;

  /// رسالة عربية جاهزة للعرض.
  final String message;

  bool get isNetworkError => statusCode == 0;
  bool get isUnauthorized => statusCode == 401;
  bool get isOutOfStock => code == 'OUT_OF_STOCK';
  bool get isConflict => statusCode == 409;

  @override
  String toString() => 'ApiException($statusCode, $code): $message';
}

/// العميل اللي كل الشاشات هتستخدمه.
///
/// مثال:
///   final api = ApiClient(tokenProvider: () async => AuthService.instance.token);
///   final books = await api.get('/api/books');
class ApiClient {
  ApiClient({
    http.Client? httpClient,
    String? baseUrl,
    this.tokenProvider,
    this.onUnauthorized,
  }) : _http = httpClient ?? http.Client(),
       _baseUrl = (baseUrl ?? NetworkConfig.baseUrl).replaceAll(
         RegExp(r'/+$'),
         '',
       );

  final http.Client _http;
  final String _baseUrl;

  /// بيرجّع التوكن الحالي. لو رجّع null الطلب بيتبعت من غير Authorization.
  final Future<String?> Function()? tokenProvider;

  /// بتتنادى لما السيرفر يرد 401 (التوكن انتهى) عشان نعمل تسجيل خروج.
  final Future<void> Function()? onUnauthorized;

  static const Duration _timeout = Duration(seconds: 20);

  String get baseUrl => _baseUrl;

  Future<Map<String, dynamic>> get(String path, {Map<String, String>? query}) =>
      _send('GET', path, query: query);

  Future<Map<String, dynamic>> post(String path, {Object? body}) =>
      _send('POST', path, body: body);

  Future<Map<String, dynamic>> patch(String path, {Object? body}) =>
      _send('PATCH', path, body: body);

  Future<Map<String, dynamic>> delete(String path, {Object? body}) =>
      _send('DELETE', path, body: body);

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
  }) async {
    final uri = Uri.parse('$_baseUrl$path').replace(queryParameters: query);

    final headers = <String, String>{'Accept': 'application/json'};
    if (body != null) {
      headers['Content-Type'] = 'application/json; charset=utf-8';
    }

    // أهم سطر في الملف: التوكن بيتحط في الهيدر Authorization: Bearer ...
    final token = await tokenProvider?.call();
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    http.Response response;
    try {
      final request = http.Request(method, uri)..headers.addAll(headers);
      if (body != null) {
        request.body = jsonEncode(body);
      }
      final streamed = await _http.send(request).timeout(_timeout);
      response = await http.Response.fromStream(streamed);
    } on TimeoutException {
      throw ApiException(0, 'TIMEOUT', 'السيرفر اتأخر في الرد، جرّبي تاني');
    } catch (_) {
      // أي مشكلة اتصال (نت مقطوع، سيرفر مقفول، عنوان غلط) بتوصل هنا.
      throw ApiException(0, 'NETWORK', 'مفيش اتصال بالسيرفر، اتأكدي من النت');
    }

    final decoded = _decode(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    if (response.statusCode == 401) {
      await onUnauthorized?.call();
    }

    final code = decoded['error']?.toString() ?? 'HTTP_${response.statusCode}';
    final message = decoded['message']?.toString() ?? 'حصل خطأ غير متوقع';
    throw ApiException(response.statusCode, code, message);
  }

  Map<String, dynamic> _decode(String raw) {
    if (raw.trim().isEmpty) return <String, dynamic>{};
    try {
      final value = jsonDecode(raw);
      if (value is Map<String, dynamic>) return value;
      return <String, dynamic>{'data': value};
    } catch (_) {
      return <String, dynamic>{'raw': raw};
    }
  }

  void close() => _http.close();
}
