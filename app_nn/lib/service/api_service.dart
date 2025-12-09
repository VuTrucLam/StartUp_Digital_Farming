import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';



class ApiService {
  // Đang chạy Flutter Web => dùng 127.0.0.1
  static const String _ip = '127.0.0.1';  
  static const String _port = '5000';
  final String baseUrl = 'http://$_ip:$_port';

 // Lấy danh sách bài viết
Future<List<dynamic>> getForumPosts() async {
  final url = Uri.parse("$baseUrl/forum/posts");

  try {
    final res = await http.get(url, headers: {
      "Accept": "application/json",
      "Content-Type": "application/json",
    });

    if (res.statusCode == 200) {
      final data = json.decode(res.body);
      return (data is List) ? data : [];
    }
  } catch (e) {
    print("❌ EXCEPTION GET POSTS: $e");
  }
  return [];
}



// Tạo bài viết (không ảnh)
Future<bool> createForumPost({
  required String userId,
  required String userName,
  String userAvatar = "",
  required String content,
  String? image,
  String? video,
  String? category,
}) async {
  final url = Uri.parse("$baseUrl/forum/create");

  final res = await http.post(
    url,
    headers: {"Content-Type": "application/json"},
    body: json.encode({
      "user_id": userId,
      "user_name": userName,
      "user_avatar": userAvatar,
      "content": content,
      "image": image,
      "video": video,
      "category": category,
      "comments": [],

    }),
  );

  return res.statusCode == 201;
}



// ⭐ SỬA CHUẨN — KHÔNG NỐI $baseUrl TRONG HÀM NÀY
Future<String?> uploadFile(PlatformFile file) async {
  final url = Uri.parse("$baseUrl/forum/upload");

  var request = http.MultipartRequest("POST", url);
  request.files.add(
    http.MultipartFile.fromBytes("file", file.bytes!, filename: file.name),
  );

  final res = await request.send();
  final body = await res.stream.bytesToString();

  if (res.statusCode == 200) {
    // Backend trả: "/uploads/xxxx.jpg"
    return json.decode(body)["url"];
  }
  return null;
}



// Tạo post với ảnh/video
Future<bool> createMediaPost({
  required String userId,
  required String userName,
  String userAvatar = "",
  String content = "",
  String? image,
  String? video,
  String? category,
}) async {
  final url = Uri.parse("$baseUrl/forum/create_media");

  final res = await http.post(
    url,
    headers: {"Content-Type": "application/json"},
    body: json.encode({
      "user_id": userId,
      "user_name": userName,
      "user_avatar": userAvatar,
      "content": content,
      "image": image,   // <- gửi đúng
      "video": video,
      "comments": [],
      "category": category,
    }),
  );

  return res.statusCode == 201;
}

// Thêm comment
Future<bool> addComment(String postId, String userId, String content) async {
  final url = Uri.parse("$baseUrl/forum/comment/$postId");
  final res = await http.post(
    url,
    headers: {"Content-Type": "application/json"},
    body: jsonEncode({"user_id": userId, "content": content}),
  );
  return res.statusCode == 200;
}

// Lấy comment
Future<List<dynamic>> getComments(String postId) async {
  final url = Uri.parse("$baseUrl/forum/comments/$postId");
  final res = await http.get(url, headers: {"Accept": "application/json"});
  if (res.statusCode == 200) return jsonDecode(res.body);
  return [];
}




  /// API Hello
  Future<String> getHello() async {
    final response = await http.get(Uri.parse('$baseUrl/hello'));
    if (response.statusCode == 200) {
      final decoded = utf8.decode(response.bodyBytes);
      final data = jsonDecode(decoded);
      return data['message'] ?? '';
    }
    throw Exception('Lỗi API getHello: ${response.statusCode}');
  }

  /// API Mock Data
  Future<Map<String, dynamic>> getMockData() async {
    final response = await http.get(Uri.parse('$baseUrl/mock-data'));
    if (response.statusCode == 200) {
      final decoded = utf8.decode(response.bodyBytes);
      final data = jsonDecode(decoded);
      return data;
    }
    throw Exception('Lỗi API getMockData: ${response.statusCode}');
  }

  /// Hỏi AI (nếu có endpoint /ask)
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

  /// API Tạo lô mới
  Future<Map<String, dynamic>> createPlot({
    required String userId,
    required String name,
    required String datePlanted,
    int? treeCount,
    String? variety,
    String status = 'active',
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/plots'),
      headers: {'Content-Type': 'application/json; charset=utf-8'},
      body: jsonEncode({
        'user_id': userId,
        'name': name,
        'date_planted': datePlanted,
        'tree_count': treeCount,
        'variety': variety,
        'status': status,
      }),
    );

    final decoded = utf8.decode(response.bodyBytes);
    final data = jsonDecode(decoded);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    }
    throw Exception('Lỗi API createPlot: ${response.statusCode} - ${data['error'] ?? decoded}');
  }

  /// API Lấy tất cả lô của 1 user
  Future<List<Map<String, dynamic>>> getPlotsByUser(String userId) async {
    final response = await http.get(Uri.parse('$baseUrl/plots/$userId'));
    final decoded = utf8.decode(response.bodyBytes);
    final data = jsonDecode(decoded);
    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(data['plots'] ?? []);
    }
    throw Exception('Lỗi API getPlotsByUser: ${response.statusCode} - ${data['error'] ?? decoded}');
  }

  /// API Thêm care log
  Future<Map<String, dynamic>> addCareLog({
    required String plotId,
    required String activity,
    String? date,
    String? detail,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/care_logs'),
      headers: {'Content-Type': 'application/json; charset=utf-8'},
      body: jsonEncode({
        'plot_id': plotId,
        'activity': activity,
        'date': date,
        'detail': detail,
      }),
    );

    final decoded = utf8.decode(response.bodyBytes);
    final data = jsonDecode(decoded);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    }
    throw Exception('Lỗi API addCareLog: ${response.statusCode} - ${data['error'] ?? decoded}');
  }

  /// API Lấy care logs theo lô
  Future<List<Map<String, dynamic>>> getCareLogs(String plotId) async {
    final response = await http.get(Uri.parse('$baseUrl/care_logs/$plotId'));
    final decoded = utf8.decode(response.bodyBytes);
    final data = jsonDecode(decoded);
    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(data['care_logs'] ?? []);
    }
    throw Exception('Lỗi API getCareLogs: ${response.statusCode} - ${data['error'] ?? decoded}');
  }

  /// API Lấy suggestions theo lô
  Future<List<Map<String, dynamic>>> getSuggestionsByPlot(String plotId) async {
    final response = await http.get(Uri.parse('$baseUrl/suggestions/plot/$plotId'));
    final decoded = utf8.decode(response.bodyBytes);
    final data = jsonDecode(decoded);
    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(data['suggestions'] ?? []);
    }
    throw Exception('Lỗi API getSuggestionsByPlot: ${response.statusCode} - ${data['error'] ?? decoded}');
  }

  /// API Tạo harvest export
  Future<Map<String, dynamic>> createExport({
    required String plotId,
    required String exportDate, // "YYYY-MM-DD"
    required int exportQuantity,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/harvest_exports'),
      headers: {'Content-Type': 'application/json; charset=utf-8'},
      body: jsonEncode({
        'plot_id': plotId,
        'export_date': exportDate,
        'export_quantity': exportQuantity,
      }),
    );

    final decoded = utf8.decode(response.bodyBytes);
    final data = jsonDecode(decoded);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    }
    throw Exception('Lỗi API createExport: ${response.statusCode} - ${data['error'] ?? decoded}');
  }

  /// API Lấy export theo lô
  Future<List<Map<String, dynamic>>> getExportsByPlot(String plotId) async {
    final response = await http.get(Uri.parse('$baseUrl/harvest_exports/$plotId'));
    final decoded = utf8.decode(response.bodyBytes);
    final data = jsonDecode(decoded);
    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(data);
    }
    throw Exception('Lỗi API getExportsByPlot: ${response.statusCode} - ${data['error'] ?? decoded}');
  }

  // =================== Notifications ===================

  /// API Lấy danh sách thông báo từ MongoDB
  Future<List<Map<String, dynamic>>> getNotifications() async {
    final response = await http.get(Uri.parse('$baseUrl/notifications'));
    final decoded = utf8.decode(response.bodyBytes);
    final data = jsonDecode(decoded);
    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(data['notifications'] ?? []);
    }
    throw Exception('Lỗi API getNotifications: ${response.statusCode} - ${data['error'] ?? decoded}');
  }

  /// API đánh dấu tất cả thông báo đã đọc
  Future<void> markAllRead() async {
    final response = await http.post(Uri.parse('$baseUrl/notifications/mark-read'));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final decoded = utf8.decode(response.bodyBytes);
      final data = jsonDecode(decoded);
      throw Exception('Lỗi API markAllRead: ${response.statusCode} - ${data['error'] ?? decoded}');
    }
  }

  /// API xóa tất cả thông báo
  Future<void> deleteAllNotifications() async {
    final response = await http.delete(Uri.parse('$baseUrl/notifications'));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final decoded = utf8.decode(response.bodyBytes);
      final data = jsonDecode(decoded);
      throw Exception('Lỗi API deleteAllNotifications: ${response.statusCode} - ${data['error'] ?? decoded}');
    }
  }

    /// API sinh notification ngẫu nhiên (dùng để test)
  Future<Map<String, dynamic>> generateNotification() async {
    final response = await http.post(Uri.parse('$baseUrl/notifications/generate'));
    final decoded = utf8.decode(response.bodyBytes);
    final data = jsonDecode(decoded);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    }
    throw Exception('Lỗi API generateNotification: ${response.statusCode} - ${data['error'] ?? decoded}');
  }

}
