import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

class GardenMapPage extends StatefulWidget {
  const GardenMapPage({super.key});

  @override
  _GardenMapPageState createState() => _GardenMapPageState();
}

class _GardenMapPageState extends State<GardenMapPage> {
  List<Map<String, dynamic>> lots = [];

  @override
  void initState() {
    super.initState();
    // Thêm dữ liệu mẫu để kiểm tra, bao gồm trạng thái "Đã xuất"
    lots = [
      {"name": "A1", "tree_count": 50, "variety": "Moka", "status": "Trồng", "recommendation_level": "low"},
      {"name": "A2", "tree_count": 100, "variety": "Arabica", "status": "Đã xuất", "recommendation_level": "medium"},
      {"name": "A3", "tree_count": 100, "variety": "Moka", "status": "Trồng", "recommendation_level": "low"},
      {"name": "B1", "tree_count": 200, "variety": "Trana", "status": "Đã xuất", "recommendation_level": "high"},
      {"name": "B2", "tree_count": 200, "variety": "Trana", "status": "Trồng", "recommendation_level": "high"},
    ];
    _loadLotsFromServer();
  }

  String _getHost() {
    if (kIsWeb) return 'localhost';
    return '10.0.2.2'; // Kiểm tra lại địa chỉ API
  }

  Future<void> _loadLotsFromServer() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('user_id');
    if (userId == null) return;

    final url = Uri.parse("http://${_getHost()}:5000/plots/$userId");
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // Lọc các lô không có trạng thái "Đã xuất"
        setState(() {
          lots = List<Map<String, dynamic>>.from(data['plots'])
              .where((lot) => lot['status'] != "Đã xuất")
              .toList();
        });
      } else {
        print("Lỗi load lots: ${response.body}");
      }
    } catch (e) {
      print("Lỗi kết nối server: $e");
    }
  }

  Color _getLotColor(Map<String, dynamic> lot) {
    final level = lot["recommendation_level"] ?? "low";
    switch (level) {
      case "high":
        return Colors.red[200]!;
      case "medium":
        return Colors.yellow[200]!;
      default:
        return Colors.green[50]!;
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount = (screenWidth ~/ 200).clamp(1, 4);

    // Nhóm lô theo vườn (A, B, ...)
    Map<String, List<Map<String, dynamic>>> groupedLots = {};
    for (var lot in lots) {
      String garden = lot['name'][0];
      if (!groupedLots.containsKey(garden)) {
        groupedLots[garden] = [];
      }
      groupedLots[garden]!.add(lot);
    }

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Sơ Đồ Vườn Ươm"),
        backgroundColor: Colors.green,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Diện tích & Khoảng cách luống
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _infoItem(Icons.straighten, "Diện tích", "30m x 50m", Colors.blue, screenWidth),
                  _infoItem(Icons.navigation, "Khoảng cách luống", "0.45m", Colors.purple, screenWidth),
                ],
              ),
              const SizedBox(height: 12),

              // Hướng Bắc
              Text(
                "Hướng Bắc ↑",
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: screenWidth < 360 ? 12 : 14,
                ),
              ),
              const SizedBox(height: 8),

              // Hiển thị các vườn
              Column(
                mainAxisSize: MainAxisSize.min,
                children: groupedLots.entries.map((entry) {
                  String garden = entry.key;
                  List<Map<String, dynamic>> gardenLots = entry.value;
                  // Gán màu viền theo vườn
                  Color borderColor = garden == 'A' ? Colors.green : (garden == 'B' ? Colors.orange : Colors.grey);
                  return _gardenBlock(garden, gardenLots, crossAxisCount, screenWidth, borderColor);
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoItem(IconData icon, String label, String value, Color color, double screenWidth) {
    return Row(
      children: [
        Icon(icon, size: screenWidth < 360 ? 16 : 18, color: color),
        const SizedBox(width: 4),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: screenWidth < 360 ? 10 : 12,
                color: Colors.grey,
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: screenWidth < 360 ? 12 : 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _gardenBlock(String garden, List<Map<String, dynamic>> lots, int crossAxisCount, double screenWidth, Color borderColor) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: borderColor, width: 2), // Chỉ giữ viền màu
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            "Vườn $garden",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: screenWidth < 360 ? 16 : 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 6,
              mainAxisSpacing: 6,
              childAspectRatio: screenWidth < 360 ? 1.8 : 1.5,
            ),
            itemCount: lots.length,
            itemBuilder: (context, index) {
              final lot = lots[index];
              return _lotCard(lot, screenWidth);
            },
          ),
        ],
      ),
    );
  }

  Widget _lotCard(Map<String, dynamic> lot, double screenWidth) {
    return Container(
      padding: EdgeInsets.all(screenWidth < 360 ? 4 : 6),
      decoration: BoxDecoration(
        color: _getLotColor(lot),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            lot['name'],
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: screenWidth < 360 ? 12 : 14,
            ),
          ),
          Text(
            "Cây: ${lot['tree_count']}",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: screenWidth < 360 ? 10 : 12),
          ),
          Text(
            "Giống: ${lot['variety']}",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: screenWidth < 360 ? 10 : 12),
          ),
          Text(
            "Trạng thái: ${lot['status']}",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: screenWidth < 360 ? 10 : 12),
          ),
        ],
      ),
    );
  }
}