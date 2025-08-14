import 'package:http/http.dart' as http;

class ApiService {
  final String baseUrl = 'http://192.168.1.4:5000';

  Future<String> getHello() async {
    final response = await http.get(Uri.parse('$baseUrl/hello'));

    if (response.statusCode == 200) {
      return response.body; // Trả về dữ liệu từ API
    } else {
      throw Exception('Failed to load data');
    }
  }
}
