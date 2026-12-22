import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_client.dart';
import 'settings.dart';

/// وضعیت ورود کاربر: ثبت‌نام، ورود، ماندن در حساب، ویرایش پروفایل و خروج.
class Session {
  Session._();

  static const _tokenKey = 'auth_token';

  /// موقع شروع اپ: اگه توکن ذخیره شده باشد، کاربر را از سرور می‌گیرد.
  /// اگه سرور خاموش باشد، توکن می‌ماند و دفعه‌ی بعد دوباره امتحان می‌شود.
  static Future<bool> restore() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_tokenKey);
    if (saved == null) return false;

    ApiClient.token = saved;
    try {
      _apply(await ApiClient.get('/me', notifyUnauthorized: false));
      return true;
    } on ApiException catch (e) {
      ApiClient.token = null;
      if (e.statusCode == 401) {
        await prefs.remove(_tokenKey);
      }
      return false;
    }
  }

  static Future<void> login(String identifier, String password) async {
    final data = await ApiClient.post('/auth/login', {
      'identifier': identifier,
      'password': password,
    });
    await _start(data);
  }

  static Future<void> register(
    String name,
    String identifier,
    String password,
  ) async {
    final data = await ApiClient.post('/auth/register', {
      'name': name,
      'identifier': identifier,
      'password': password,
    });
    await _start(data);
  }

  /// ذخیره‌ی ویرایش پروفایل روی سرور.
  static Future<void> updateProfile({
    required String name,
    required String email,
    required String phone,
  }) async {
    final data = await ApiClient.put('/me', {
      'name': name,
      'email': email,
      'phone': phone,
    });
    _apply(data);
  }

  /// آپلود عکس پروفایل.
  static Future<void> uploadAvatar(List<int> bytes, String filename) async {
    final data = await ApiClient.upload(
      '/me/avatar',
      field: 'file',
      bytes: bytes,
      filename: filename,
    );
    _apply(data);
  }

  static Future<void> logout() async {
    ApiClient.token = null;
    Settings.resetProfile();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  static Future<void> _start(Map<String, dynamic> data) async {
    final token = data['token'] as String;
    ApiClient.token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    _apply(data['user'] as Map<String, dynamic>);
  }

  static void _apply(Map<String, dynamic> user) {
    Settings.username.value = user['name'] as String;
    Settings.email.value = (user['email'] as String?) ?? '';
    Settings.phone.value = (user['phone'] as String?) ?? '';
    final avatar = user['avatar_url'] as String?;
    Settings.avatarUrl.value =
        avatar == null ? null : '${ApiClient.baseUrl}$avatar';
  }
}