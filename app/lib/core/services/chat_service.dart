import 'api_client.dart';

class ChatService {
  ChatService._();

  /// پیام‌ها را (همراه توکن ورود) به بک‌اند می‌فرستد و پاسخ دستیار را برمی‌گرداند.
  /// اسم کاربر را خود سرور از حساب او می‌خواند.
  static Future<String> send({
    required List<Map<String, String>> messages,
  }) async {
    final data = await ApiClient.post('/chat', {'messages': messages});
    return data['reply'] as String;
  }
}