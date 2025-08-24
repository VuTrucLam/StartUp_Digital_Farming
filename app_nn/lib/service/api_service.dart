import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String _ip = '10.0.2.2        ';
  static const String _port = '5000';
  final String baseUrl = 'http://$_ip:$_port';

  Future<String> getHello() async {
    final response = await http.get(Uri.parse('$baseUrl/hello'));
    if (response.statusCode == 200) {
      return utf8.decode(response.bodyBytes);
    }
    throw Exception(
      'Lỗi API getHello: ${response.statusCode} - ${utf8.decode(response.bodyBytes)}',
    );
  }

  Future<String> askAI(String question) async {
    final response = await http.post(
      Uri.parse('$baseUrl/ask'),
      headers: {'Content-Type': 'application/json; charset=utf-8'},
      body: jsonEncode({'question': question}),
    );
    if (response.statusCode == 200) {
      final decoded = utf8.decode(response.bodyBytes);
      final data = jsonDecode(decoded);
      return data['answer']?.toString().trim() ?? 'Không có câu trả lời';
    }
    throw Exception(
      'Lỗi API askAI: ${response.statusCode} - ${utf8.decode(response.bodyBytes)}',
    );
  }
}
