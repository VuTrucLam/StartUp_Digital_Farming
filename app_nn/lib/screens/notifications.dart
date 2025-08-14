import 'package:flutter/material.dart';

class NotificationItem {
  final String title;
  final String message;
  final String time;
  final String level; // "Cao", "TB", "Thấp"
  final Color bgColor;
  final Color iconColor;
  final IconData icon;

  NotificationItem({
    required this.title,
    required this.message,
    required this.time,
    required this.level,
    required this.bgColor,
    required this.iconColor,
    required this.icon,
  });
}

class NotificationsPage extends StatelessWidget {
  final List<NotificationItem> notifications = [
    NotificationItem(
      title: "Cảnh báo độ ẩm thấp",
      message: "Luống A có độ ẩm đất giảm xuống 35%, cần tưới nước ngay",
      time: "5 phút trước",
      level: "Cao",
      bgColor: Colors.yellow.shade100,
      iconColor: Colors.orange,
      icon: Icons.warning_amber_rounded,
    ),
    NotificationItem(
      title: "Hoàn thành tưới nước",
      message: "Robot đã hoàn thành tưới nước cho luống B và C",
      time: "15 phút trước",
      level: "TB",
      bgColor: Colors.green.shade100,
      iconColor: Colors.green,
      icon: Icons.check_circle_outline,
    ),
    NotificationItem(
      title: "Lịch bón phân",
      message: "Đến chu kỳ bón phân NPK cho toàn vườn (ngày mai)",
      time: "1 giờ trước",
      level: "TB",
      bgColor: Colors.blue.shade100,
      iconColor: Colors.blue,
      icon: Icons.calendar_today,
    ),
    NotificationItem(
      title: "Phát hiện bệnh tật",
      message: "AI phát hiện 3 cây có dấu hiệu vàng lá ở luống D",
      time: "2 giờ trước",
      level: "Cao",
      bgColor: Colors.red.shade100,
      iconColor: Colors.red,
      icon: Icons.error_outline,
    ),
    NotificationItem(
      title: "Cập nhật thành công",
      message: "Đã cập nhật thông tin 45 cây mới vào hệ thống",
      time: "3 giờ trước",
      level: "Thấp",
      bgColor: Colors.teal.shade100,
      iconColor: Colors.teal,
      icon: Icons.update,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: EdgeInsets.all(16),
      child: Container(
        padding: EdgeInsets.all(16),
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Thông Báo",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.red.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    "2 mới",
                    style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                  ),
                ),
                Spacer(),
                IconButton(
                  icon: Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            SizedBox(height: 8),

            // Danh sách thông báo
            Expanded(
              child: ListView.builder(
                itemCount: notifications.length,
                itemBuilder: (context, index) {
                  final item = notifications[index];
                  return Container(
                    margin: EdgeInsets.only(bottom: 8),
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: item.bgColor,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(item.icon, color: item.iconColor, size: 28),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.title,
                                      style: TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  Container(
                                    padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      item.level,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: item.level == "Cao"
                                            ? Colors.red
                                            : item.level == "TB"
                                                ? Colors.orange
                                                : Colors.green,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 4),
                              Text(item.message, style: TextStyle(fontSize: 13)),
                              SizedBox(height: 4),
                              Text(
                                item.time,
                                style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                  );
                },
              ),
            ),

            SizedBox(height: 8),

            // Footer buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.blue),
                    ),
                    child: Text("Đánh dấu đã đọc", style: TextStyle(color: Colors.blue)),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                    ),
                    child: Text("Xóa tất cả", style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
