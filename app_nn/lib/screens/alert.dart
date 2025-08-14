import 'package:flutter/material.dart';

class AlertPage extends StatelessWidget {
  const AlertPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          'Cảnh Báo & Giải Pháp',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 10, top: 8, bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.red[50],
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              "1 cảnh báo",
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
          )
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          _alertCard(
            title: "Độ ẩm đất thấp",
            level: "Cao",
            levelColor: Colors.red,
            description: "Độ ẩm đất giảm xuống 35%, cần tưới nước",
            solution: "Tưới nước ngay lập tức, tăng tần suất tưới lên 2 lần/ngày",
            icon: Icons.warning_amber_rounded,
            backgroundColor: Colors.yellow[50]!,
            time: "30 phút trước",
          ),
          _alertCard(
            title: "Thời điểm bón phân",
            level: "Trung bình",
            levelColor: Colors.orange,
            description: "Đã đến chu kỳ bón phân NPK (15 ngày)",
            solution: "Bón phân NPK 16-16-8 với liều lượng 2kg/100m²",
            icon: Icons.info_outline,
            backgroundColor: Colors.blue[50]!,
            time: "2 giờ trước",
          ),
          _alertCard(
            title: "Điều kiện thời tiết thuận lợi",
            level: "Thấp",
            levelColor: Colors.green,
            description: "Thời tiết ổn định, nhiệt độ và độ ẩm lý tưởng",
            solution: "Duy trì chế độ chăm sóc hiện tại",
            icon: Icons.check_circle_outline,
            backgroundColor: Colors.green[50]!,
            time: "1 ngày trước",
          ),
        ],
      ),
    );
  }

  static Widget _alertCard({
    required String title,
    required String level,
    required Color levelColor,
    required String description,
    required String solution,
    required IconData icon,
    required Color backgroundColor,
    required String time,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tiêu đề + Mức độ
          Row(
            children: [
              Icon(icon, color: levelColor, size: 22),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: levelColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  level,
                  style: TextStyle(color: levelColor, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(description, style: const TextStyle(fontSize: 14)),

          const SizedBox(height: 10),

          // Khung giải pháp
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.lightbulb_outline, color: Colors.orange, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "Giải pháp khuyến nghị:\n$solution",
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),
          Text(
            time,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
