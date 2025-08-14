import 'package:flutter/material.dart';

class DiaryPage extends StatelessWidget {
  const DiaryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Sổ Nhật Ký', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.add, color: Colors.white),
            label: const Text("Thêm mới", style: TextStyle(color: Colors.white)),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
          ),
          const SizedBox(width: 10)
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: ListView(
          children: [
            // Ngày + tiến độ
            Row(
              children: [
                const Icon(Icons.calendar_today, color: Colors.blue),
                const SizedBox(width: 6),
                const Text("7/11/2024",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const Spacer(),
                Text("2/3 hoàn thành",
                    style: TextStyle(color: Colors.blue[700])),
              ],
            ),
            const SizedBox(height: 10),

            // Công việc thực hiện
            const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green),
                SizedBox(width: 6),
                Text("Công việc thực hiện",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 10),

            _taskItem("Tưới nước sáng", "06:00", Colors.green[50]!, Icons.check_circle, Colors.green),
            _taskItem("Kiểm tra bệnh tật", "09:00", Colors.green[50]!, Icons.check_circle, Colors.green),
            _taskItem("Bón phân NPK", "16:00", Colors.amber[50]!, Icons.access_time, Colors.orange),

            _infoCard("Phân bón sử dụng", "NPK 16-16-8, 2kg/100m²", Colors.green[50]!),
            _infoCard("Thuốc BVTV", "Không sử dụng", Colors.blue[50]!),
            _infoCard("Tình trạng cây", "Tốt, lá xanh tươi", Colors.purple[50]!),
            _infoCard("Thời tiết", "Nắng nhẹ, 26°C", Colors.orange[50]!),
            _infoCard("Ghi chú", "Phát hiện 2 cây có dấu hiệu vàng lá nhẹ ở luống B", Colors.grey[200]!),

            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.image, size: 18, color: Colors.grey),
                const SizedBox(width: 4),
                const Text("2 hình ảnh", style: TextStyle(color: Colors.grey)),
                const Spacer(),
                TextButton(
                  onPressed: () {},
                  child: const Text("Xem chi tiết"),
                )
              ],
            )
          ],
        ),
      ),
    );
  }

  static Widget _taskItem(String title, String time, Color bgColor, IconData icon, Color iconColor) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: Icon(icon, color: iconColor),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        trailing: Text(time, style: const TextStyle(color: Colors.grey)),
      ),
    );
  }

  static Widget _infoCard(String title, String content, Color bgColor) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 4),
          Text(content, style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }
}
