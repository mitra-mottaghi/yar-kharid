import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, [this.statusCode]);

  @override
  String toString() => message;
}

/// ارتباط با بک‌اند (با توکن ورود).
class ApiClient {
  ApiClient._();

  /// آدرس بک‌اند. پیش‌فرض برای کروم و دسکتاپ است.
  /// برای آدرس دیگر موقع اجرا بده، مثلاً:
  ///   flutter run --dart-define=API_URL=http://10.0.2.2:8000
  /// (10.0.2.2 آدرس کامپیوتر شما از داخل شبیه‌ساز اندروید است.)
  static const baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://127.0.0.1:8000',
  );

  /// توکن ورود؛ بعد از ورود موفق مقدار می‌گیرد.
  static String? token;

  /// وقتی سرور توکن را نپذیرد (نشست تمام شده) صدا زده می‌شود.
  static void Function()? onUnauthorized;

  static Map<String, String> get _headers => {
        'Content-Type': 'application/json; charset=utf-8',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  static Future<Map<String, dynamic>> get(
    String path, {
    bool notifyUnauthorized = true,
  }) async {
    final data = await _send(
      () => http.get(Uri.parse('$baseUrl$path'), headers: _headers),
      notifyUnauthorized: notifyUnauthorized,
    );
    if (data is Map<String, dynamic>) return data;
    throw const ApiException('پاسخ سرور نامعتبر است');
  }

  /// برای مسیرهایی که لیست برمی‌گردانند (مثل /products).
  static Future<List<dynamic>> getList(
    String path, {
    Map<String, String>? query,
  }) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: query);
    final data = await _send(() => http.get(uri, headers: _headers));
    if (data is List) return data;
    throw const ApiException('پاسخ سرور نامعتبر است');
  }

  static Future<Map<String, dynamic>> post(
    String path,
    Map<String, dynamic> body,
  ) async {
    final data = await _send(
      () => http.post(
        Uri.parse('$baseUrl$path'),
        headers: _headers,
        body: jsonEncode(body),
      ),
    );
    if (data is Map<String, dynamic>) return data;
    throw const ApiException('پاسخ سرور نامعتبر است');
  }

  static Future<Map<String, dynamic>> put(
    String path,
    Map<String, dynamic> body,
  ) async {
    final data = await _send(
      () => http.put(
        Uri.parse('$baseUrl$path'),
        headers: _headers,
        body: jsonEncode(body),
      ),
    );
    if (data is Map<String, dynamic>) return data;
    throw const ApiException('پاسخ سرور نامعتبر است');
  }

  /// آپلود فایل (مثلاً عکس پروفایل).
  static Future<Map<String, dynamic>> upload(
    String path, {
    required String field,
    required List<int> bytes,
    required String filename,
  }) async {
    final data = await _send(() async {
      final request = http.MultipartRequest('POST', Uri.parse('$baseUrl$path'));
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }
      request.files.add(
        http.MultipartFile.fromBytes(field, bytes, filename: filename),
      );
      final streamed = await request.send();
      return http.Response.fromStream(streamed);
    });
    if (data is Map<String, dynamic>) return data;
    throw const ApiException('پاسخ سرور نامعتبر است');
  }

  static Future<dynamic> _send(
    Future<http.Response> Function() request, {
    bool notifyUnauthorized = true,
  }) async {
    http.Response response;
    try {
      response = await request().timeout(const Duration(seconds: 20));
    } catch (_) {
      throw const ApiException(
        'ارتباط با سرور برقرار نشد. مطمئن شو بک‌اند روشن است.',
      );
    }

    // نشست تمام شده: فقط وقتی کاربر واردشده بوده خبر می‌دهیم
    if (response.statusCode == 401 && notifyUnauthorized && token != null) {
      onUnauthorized?.call();
    }

    dynamic data;
    try {
      data = jsonDecode(utf8.decode(response.bodyBytes));
    } catch (_) {
      data = null;
    }

    final ok = response.statusCode >= 200 && response.statusCode < 300;
    if (ok && data != null) return data;

    var message = 'خطایی رخ داد (${response.statusCode})';
    if (data is Map && data['detail'] is String) {
      message = data['detail'] as String;
    }
    throw ApiException(message, response.statusCode);
  }
}