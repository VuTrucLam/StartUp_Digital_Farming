import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // để format ngày giờ
import '../service/api_service.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  final ApiService api = ApiService();
  List<Map<String, dynamic>> notifications = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    fetchNotifications();
  }

  /// Lấy danh sách thông báo từ API
  Future<void> fetchNotifications() async {
    setState(() => isLoading = true);
    try {
      final data = await api.getNotifications();
      setState(() {
        notifications = data;
      });
    } catch (e) {
      debugPrint('Lỗi fetchNotifications: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không thể tải thông báo')),
        );
      }
    } finally {
      setState(() => isLoading = false);
    }
  }

  /// Đánh dấu tất cả thông báo đã đọc
  Future<void> markAllAsRead() async {
    try {
      await api.markAllRead();
      fetchNotifications();
    } catch (e) {
      debugPrint('Lỗi markAllAsRead: $e');
    }
  }

  /// Xóa tất cả thông báo
  Future<void> deleteAll() async {
    try {
      await api.deleteAllNotifications();
      fetchNotifications();
    } catch (e) {
      debugPrint('Lỗi deleteAll: $e');
    }
  }

  /// Sinh thông báo test (tùy chọn)
  Future<void> generateNotification() async {
    try {
      await api.generateNotification();
      fetchNotifications();
    } catch (e) {
      debugPrint('Lỗi generateNotification: $e');
    }
  }

  /// Hàm format ngày giờ từ string -> dd/MM/yyyy HH:mm
  String formatDate(dynamic date) {
    try {
      if (date == null) return '';
      DateTime dt = DateTime.parse(date.toString());
      return DateFormat('dd/MM/yyyy HH:mm').format(dt);
    } catch (e) {
      return date.toString();
    }
  }

  /// Xác định màu nền theo priority
  Color getBgColor(String? priority) {
    switch (priority) {
      case "Thấp":
        return Colors.red.shade100;
      case "Trung bình":
        return Colors.orange.shade100;
      case "Cao":
        return Colors.green.shade100;
      default:
        return Colors.white;
    }
  }

  /// Xác định màu chữ theo priority
  Color getTextColor(String? priority) {
    switch (priority) {
      case "Thấp":
        return Colors.red;
      case "Trung bình":
        return Colors.orange;
      case "Cao":
        return Colors.green;
      default:
        return Colors.black;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thông báo'),
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all),
            tooltip: "Đánh dấu đã đọc",
            onPressed: markAllAsRead,
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            tooltip: "Xóa tất cả",
            onPressed: deleteAll,
          ),
          IconButton(
            icon: const Icon(Icons.add_alert),
            tooltip: "Sinh thông báo test",
            onPressed: generateNotification,
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : notifications.isEmpty
              ? const Center(child: Text('Không có thông báo'))
              : RefreshIndicator(
                  onRefresh: fetchNotifications,
                  child: ListView.builder(
                    itemCount: notifications.length,
                    itemBuilder: (context, index) {
                      final n = notifications[index];
                      final priority = n['priority']?.toString();

                      return Card(
                        color: getBgColor(priority),
                        margin: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        child: ListTile(
                          leading: Icon(
                            n['is_read'] == true
                                ? Icons.notifications_none
                                : Icons.notifications_active,
                            color: n['is_read'] == true
                                ? Colors.grey
                                : Colors.blue,
                          ),
                          title: Text(
                            n['message'] ?? 'Không có thông điệp',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(n['action'] ?? ''),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                priority ?? '',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: getTextColor(priority),
                                ),
                              ),
                              Text(
                                formatDate(n['created_at']),
                                style: const TextStyle(fontSize: 10),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
