import 'dart:convert';
import 'package:http/http.dart' as http;

class ChatService {
  ChatService._();

  /// آدرس بک‌اند. روی کروم و دسکتاپ همین است؛
  /// روی شبیه‌ساز اندروید باید http://10.0.2.2:8000 باشد.
  static const baseUrl = 'http://127.0.0.1:8000';

  static Future<String> send({
    required List<Map<String, String>> messages,
    required String username,
  }) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/chat'),
          headers: {'Content-Type': 'application/json; charset=utf-8'},
          body: jsonEncode({'messages': messages, 'username': username}),
        )
        .timeout(const Duration(seconds: 30));

    if (response.statusCode != 200) {
      throw Exception('status ${response.statusCode}');
    }

    final data =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    return data['reply'] as String;
  }
}