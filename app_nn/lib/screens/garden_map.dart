import 'package:flutter/material.dart';

class GardenMapPage extends StatelessWidget {
  const GardenMapPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: Center(
          child: Container(
            width: 390,
            
            padding: const EdgeInsets.all(19),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tiêu đề
                Row(
                  children: [
                    const Icon(Icons.map, color: Colors.green),
                    const SizedBox(width: 9),
                    const Text(
                      "Sơ Đồ Vườn Ươm",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 15),

                // Diện tích & Khoảng cách luống
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _infoItem(Icons.straighten, "Diện tích", "30m x 50m", Colors.blue),
                    _infoItem(Icons.navigation, "Khoảng cách luống", "0.45m", Colors.purple),
                  ],
                ),
                const SizedBox(height: 14),

                // Hướng Bắc
                const Text("Hướng Bắc ↑", style: TextStyle(color: Colors.grey)),

                const SizedBox(height: 10),

                // Các ô đất
                _gardenBlock("A", "40 cây", "1.2m x 25m", Colors.green[50]!, Colors.green),
                _gardenBlock("B", "38 cây", "1.2m x 25m", Colors.yellow[50]!, Colors.orange),
                _gardenBlock("C", "36 cây", "1.2m x 25m", Colors.green[50]!, Colors.teal),
                _gardenBlock("D", "32 cây", "1.2m x 25m", Colors.red[50]!, Colors.red),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Widget _infoItem(IconData icon, String label, String value, Color color) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 4),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
          ],
        )
      ],
    );
  }

  static Widget _gardenBlock(String label, String trees, String size, Color bgColor, Color textColor) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: textColor,
            child: Text(label, style: const TextStyle(color: Colors.white)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(trees, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(size, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
