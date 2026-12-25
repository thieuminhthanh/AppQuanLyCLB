import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/models.dart';

class ApiService {
  static const String _baseUrl =
      'https://jsonplaceholder.typicode.com/posts?_limit=8';

  Future<List<Announcement>> fetchAnnouncements() async {
    try {
      final response = await http
          .get(
            Uri.parse(_baseUrl),
            headers: const {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
        return data
            .map((item) => Announcement.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Máy chủ phản hồi lỗi HTTP ${response.statusCode}');
      }
    } catch (e) {
      throw Exception(
        'Không thể tải thông báo từ REST API. Vui lòng kiểm tra kết nối mạng.',
      );
    }
  }
}
