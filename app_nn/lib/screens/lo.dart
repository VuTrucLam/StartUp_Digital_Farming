// lib/pages/lo_page.dart
import 'dart:convert';
import 'package:app_nn/screens/chat_ai.dart';
import 'package:app_nn/screens/plan_market.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'forum_page.dart'; // Đảm bảo bạn đã có file này

// Các trang tạm (bạn sẽ thay bằng trang thật sau)
class MarketPage extends StatelessWidget {
  const MarketPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text("Sàn giao dịch", style: TextStyle(fontSize: 24, color: Colors.green)),
      ),
    );
  }
}

class ChatAIPage1 extends StatelessWidget {
  const ChatAIPage1({super.key});
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text("Chat AI", style: TextStyle(fontSize: 24, color: Colors.green)),
      ),
    );
  }
}

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text("Trang cá nhân", style: TextStyle(fontSize: 24, color: Colors.green)),
      ),
    );
  }
}

// ==================== MAIN TAB CONTAINER ====================
class LoPage extends StatefulWidget {
  const LoPage({super.key});
  @override
  State<LoPage> createState() => _LoPageState();
}

class _LoPageState extends State<LoPage> {
  int _selectedIndex = 0;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    // KHÔNG dùng MediaQuery ở đây → an toàn 100%
    _pages = [
      const _LuongTab(),                                          // Tab 0
      const PlantMarketPage(key: PageStorageKey('market')),         // Tab 1
      const ChatAIPage(key: PageStorageKey('chat_ai')),          // Tab 2
      const ForumPage(key: PageStorageKey('forum')),             // Tab 3 - Diễn đàn
      const AccountPage(key: PageStorageKey('account')),         // Tab 4
    ];
  }

  void _onItemTapped(int index) {
    if (_selectedIndex == index) return;
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.eco), label: 'Luống'),
          BottomNavigationBarItem(icon: Icon(Icons.storefront), label: 'Sàn'),
          BottomNavigationBarItem(icon: Icon(Icons.chat), label: 'Chat AI'),
          BottomNavigationBarItem(icon: Icon(Icons.forum), label: 'Diễn đàn'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Tôi'),
        ],
      ),
    );
  }
}

// ==================== TRANG LUỐNG ĐƯỢC TÁCH RIÊNG (AN TOÀN VỚI MediaQuery) ====================
class _LuongTab extends StatefulWidget {
  const _LuongTab();
  @override
  State<_LuongTab> createState() => _LuongTabState();
}

class _LuongTabState extends State<_LuongTab> {
  List<Map<String, dynamic>> lots = [];
  List<Map<String, dynamic>> exportHistory = [];
  Map<String, List<Map<String, dynamic>>> groupedLots = {};

  @override
  void initState() {
    super.initState();
    _loadLotsFromServer();
    _loadExportHistory();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount = (screenWidth ~/ 200).clamp(1, 4);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Quản lý Luống & Lô"),
        backgroundColor: Colors.green,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Lịch sử lô',
            onPressed: _showHistoryDialog,
          ),
        ],
      ),
      body: groupedLots.isEmpty
          ? const Center(
              child: Text(
                "Chưa có lô nào.\nBấm + để thêm luống mới.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : _buildRowList(screenWidth, crossAxisCount),
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        backgroundColor: Colors.green,
        onPressed: _showAddRowForm,
        child: const Icon(Icons.add, size: 32),
      ),
    );
  }

  // ==================== TẤT CẢ HÀM CŨ CỦA BẠN – GIỮ NGUYÊN 100% ====================
  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$day/$month/$year';
  }

  bool _validateInput(Map<String, dynamic> lot) {
    return lot['name']?.isNotEmpty == true &&
        lot['date_planted']?.isNotEmpty == true &&
        lot['tree_count'] > 0 &&
        lot['variety']?.isNotEmpty == true &&
        lot['status']?.isNotEmpty == true;
  }

  String _getHost() => kIsWeb ? 'localhost' : '10.0.2.2';

  Color _getLotColor(Map<String, dynamic> lot) {
    final level = lot["recommendation_level"] ?? "low";
    switch (level) {
      case "high": return Colors.red[200]!;
      case "medium": return Colors.yellow[200]!;
      default: return Colors.green[50]!;
    }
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
        List<Map<String, dynamic>> loadedLots = List.from(data['plots']);
        loadedLots = loadedLots.where((lot) => lot['status'] != "Đã xuất").toList();

        setState(() {
          lots = loadedLots;
          _groupLotsByFirstLetter();
        });
      }
    } catch (e) {
      if (mounted) print("Lỗi load lô: $e");
    }
  }

  Future<void> _loadExportHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('user_id');
    if (userId == null) return;

    final url = Uri.parse("http://${_getHost()}:5000/user/$userId/exported_plots");
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          exportHistory = List<Map<String, dynamic>>.from(data);
        });
      }
    } catch (e) {
      if (mounted) print("Lỗi load lịch sử: $e");
    }
  }

  void _groupLotsByFirstLetter() {
    groupedLots.clear();
    for (var lot in lots) {
      String groupKey = lot['name']?[0].toString().toUpperCase() ?? 'N/A';
      groupedLots.putIfAbsent(groupKey, () => []);
      groupedLots[groupKey]!.add(lot);
    }
    final sorted = Map.fromEntries(groupedLots.entries.toList()..sort((a, b) => a.key.compareTo(b.key)));
    groupedLots = sorted;
  }

  Widget _buildRowList(double screenWidth, int crossAxisCount) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: groupedLots.entries.map((entry) {
          String garden = entry.key;
          List<Map<String, dynamic>> gardenLots = entry.value;
          Color borderColor = garden == 'A'
              ? Colors.green
              : (garden == 'B' ? Colors.orange : Colors.grey);
          return _gardenBlock(garden, gardenLots, crossAxisCount, screenWidth, borderColor);
        }).toList(),
      ),
    );
  }

  Widget _gardenBlock(String garden, List<Map<String, dynamic>> lots, int crossAxisCount,
      double screenWidth, Color borderColor) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: borderColor, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            "Luống $garden",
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
            itemBuilder: (context, index) => _lotCard(lots[index], screenWidth),
          ),
          const SizedBox(height: 8),
          IconButton(
            icon: const Icon(Icons.add_circle, color: Colors.green, size: 28),
            onPressed: _showAddLotForm,
            tooltip: "Thêm lô vào luống $garden",
          ),
        ],
      ),
    );
  }

  Widget _lotCard(Map<String, dynamic> lot, double screenWidth) {
    return GestureDetector(
      onTap: () async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('selected_plot_id', lot["_id"] ?? "");
        Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
      },
      child: Container(
        padding: EdgeInsets.all(screenWidth < 360 ? 4 : 6),
        decoration: BoxDecoration(
          color: _getLotColor(lot),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(lot['name'] ?? "Lô", style: TextStyle(fontWeight: FontWeight.bold, fontSize: screenWidth < 360 ? 12 : 14), textAlign: TextAlign.center),
            Text("Cây: ${lot['tree_count'] ?? 0}", style: TextStyle(fontSize: screenWidth < 360 ? 10 : 12)),
            Text("Giống: ${lot['variety'] ?? ''}", style: TextStyle(fontSize: screenWidth < 360 ? 10 : 12)),
            if (lot['status']?.toString().isNotEmpty == true)
              Text("Trạng thái: ${lot['status']}", style: TextStyle(fontSize: screenWidth < 360 ? 10 : 12)),
          ],
        ),
      ),
    );
  }

  void _showAddRowForm() {
    final nameController = TextEditingController();
    final areaController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Thêm Luống"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: "Tên luống (ví dụ: A, B, C)")),
            TextField(controller: areaController, decoration: const InputDecoration(labelText: "Diện tích (ví dụ: 30m²)")),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Hủy")),
          ElevatedButton(
            onPressed: () {
              final name = nameController.text.trim().toUpperCase();
              if (name.isNotEmpty && name.length == 1) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Luống $name đã được thêm (demo)!")));
              } else {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Tên luống phải là 1 chữ cái!")));
              }
            },
            child: const Text("Thêm"),
          ),
        ],
      ),
    );
  }

  void _showHistoryDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Lịch sử xuất lô"),
        content: exportHistory.isEmpty
            ? const Text("Chưa có lịch sử xuất lô.")
            : SizedBox(
                width: double.maxFinite,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: exportHistory.length,
                  itemBuilder: (context, index) {
                    final e = exportHistory[index];
                    return ListTile(title: Text(e["plot_name"] ?? ""), subtitle: Text("Ngày xuất: ${e["export_date"] ?? ""}"));
                  },
                ),
              ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("Đóng"))],
      ),
    );
  }

  void _showAddLotForm() {
    final nameController = TextEditingController();
    final dateController = TextEditingController();
    final treeCountController = TextEditingController();
    final varietyController = TextEditingController();
    final statusController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 20, left: 20, right: 20, top: 25),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Thêm Lô Mới", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                TextField(controller: nameController, decoration: const InputDecoration(labelText: "Tên lô (ví dụ: A1, B3)", border: OutlineInputBorder())),
                const SizedBox(height: 15),
                TextField(
                  controller: dateController,
                  readOnly: true,
                  decoration: const InputDecoration(labelText: "Ngày vào (dd/MM/yyyy)", border: OutlineInputBorder()),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2015),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null) dateController.text = _formatDate(picked);
                  },
                ),
                const SizedBox(height: 15),
                TextField(controller: treeCountController, decoration: const InputDecoration(labelText: "Số lượng cây", border: OutlineInputBorder()), keyboardType: TextInputType.number),
                const SizedBox(height: 15),
                TextField(controller: varietyController, decoration: const InputDecoration(labelText: "Loại giống", border: OutlineInputBorder())),
                const SizedBox(height: 15),
                TextField(controller: statusController, decoration: const InputDecoration(labelText: "Trạng thái", border: OutlineInputBorder())),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(child: ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text("Hủy"), style: ElevatedButton.styleFrom(backgroundColor: Colors.grey))),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                        onPressed: () async {
                          final newLot = {
                            "name": nameController.text,
                            "date_planted": dateController.text,
                            "tree_count": int.tryParse(treeCountController.text) ?? 0,
                            "variety": varietyController.text,
                            "status": statusController.text,
                          };
                          if (_validateInput(newLot)) {
                            final success = await _createLotOnServer(newLot);
                            if (success) {
                              setState(() {
                                lots.add(newLot);
                                _groupLotsByFirstLetter();
                              });
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Thêm lô thành công!"), backgroundColor: Colors.green));
                            }
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Điền đầy đủ thông tin!"), backgroundColor: Colors.red));
                          }
                        },
                        child: const Text("Lưu", style: TextStyle(color: Colors.white)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<bool> _createLotOnServer(Map<String, dynamic> lot) async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('user_id');
    if (userId == null) return false;

    final url = Uri.parse("http://${_getHost()}:5000/plots");
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "user_id": userId,
          "name": lot['name'],
          "date_planted": lot['date_planted'],
          "tree_count": lot['tree_count'],
          "variety": lot['variety'],
          "status": lot['status'],
        }),
      );
      return response.statusCode == 201;
    } catch (e) {
      print("Lỗi tạo lô: $e");
      return false;
    }
  }
}