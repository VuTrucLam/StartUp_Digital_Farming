// lib/pages/lo_page.dart
import 'dart:convert';
import 'package:app_nn/screens/chat_ai.dart';
import 'package:app_nn/screens/plan_market.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app_nn/models/bed_model.dart';
import 'package:app_nn/models/plot_model.dart';

import 'forum_page.dart'; // Đảm bảo bạn đã có file này

// Các trang tạm (bạn sẽ thay bằng trang thật sau)
class MarketPage extends StatelessWidget {
  const MarketPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text(
          "Sàn giao dịch",
          style: TextStyle(fontSize: 24, color: Colors.green),
        ),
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
        child: Text(
          "Chat AI",
          style: TextStyle(fontSize: 24, color: Colors.green),
        ),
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
        child: Text(
          "Trang cá nhân",
          style: TextStyle(fontSize: 24, color: Colors.green),
        ),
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
      const _LuongTab(), // Tab 0
      const PlantMarketPage(key: PageStorageKey('market')), // Tab 1
      const ChatAIPage(key: PageStorageKey('chat_ai')), // Tab 2
      const ForumPage(key: PageStorageKey('forum')), // Tab 3 - Diễn đàn
      const AccountPage(key: PageStorageKey('account')), // Tab 4
    ];
  }

  void _onItemTapped(int index) {
    if (_selectedIndex == index) return;
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _pages),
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
  List<Bed> beds = [];
  Map<String, List<Plot>> plotsByBedId = {};
  Map<String, String> bedNameById = {};
  List<Map<String, dynamic>> exportHistory = [];

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadBedsAndPlots();
      _loadExportHistory();
    });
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
            onPressed: _showHistoryDialog,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.green))
          : beds.isEmpty
          ? const Center(
              child: Text(
                "Chưa có luống nào.\nBấm + để thêm luống mới.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : _buildRowList(screenWidth, crossAxisCount),
      floatingActionButton: FloatingActionButton(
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
      case "high":
        return Colors.red[200]!;
      case "medium":
        return Colors.yellow[200]!;
      default:
        return Colors.green[50]!;
    }
  }

  Future<void> _loadBedsAndPlots() async {
    // Tránh gọi nhiều lần cùng lúc
    if (_isLoading) return;

    setState(() => _isLoading = true);

    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('user_id');

    if (userId == null || userId.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Không tìm thấy thông tin người dùng")),
        );
        setState(() => _isLoading = false);
      }
      return;
    }

    final host = _getHost();

    try {
      // =================== LẤY DANH SÁCH LUỐNG ===================
      final bedsResponse = await http.get(
        Uri.parse("http://$host:5000/beds/$userId"),
      );

      if (!mounted) return;

      if (bedsResponse.statusCode != 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Lỗi server: ${bedsResponse.statusCode}")),
        );
        setState(() => _isLoading = false);
        return;
      }

      final Map<String, dynamic> body = jsonDecode(bedsResponse.body);
      print("BACKEND TRẢ VỀ /beds/$userId:");
      print(body);

      final bedsJson = body['beds'];
      if (bedsJson == null || bedsJson is! List) {
        print("Không có luống nào");
        setState(() {
          beds = [];
          plotsByBedId = {};
          _isLoading = false;
        });
        return;
      }

      final List<Bed> loadedBeds = bedsJson
          .map((e) => Bed.fromJson(e as Map<String, dynamic>))
          .toList();

      // =================== LẤY PLOTS CHO TỪNG LUỐNG ===================
      final Map<String, List<Plot>> plotsMap = {};

      for (var bed in loadedBeds) {
        try {
          final plotsResponse = await http.get(
            Uri.parse("http://$host:5000/plots/${bed.id}"),
          );

          if (plotsResponse.statusCode == 200) {
            final plotsBody = jsonDecode(plotsResponse.body);
            final plotsList = plotsBody['plots'];
            if (plotsList is List) {
              plotsMap[bed.id] = plotsList
                  .map((e) => Plot.fromJson(e as Map<String, dynamic>))
                  .where((p) => p.status != "Đã xuất")
                  .toList();
            } else {
              plotsMap[bed.id] = [];
            }
          } else {
            plotsMap[bed.id] = [];
          }
        } catch (e) {
          plotsMap[bed.id] = [];
          print("Lỗi load plots cho luống ${bed.id}: $e");
        }
      }

      if (mounted) {
        setState(() {
          beds = loadedBeds;
          plotsByBedId = plotsMap;
          _isLoading = false;
        });
      }
    } catch (e) {
      print("Lỗi load beds & plots: $e");
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Lỗi kết nối server")));
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _loadExportHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('user_id');
    if (userId == null) return;

    final url = Uri.parse(
      "http://${_getHost()}:5000/user/$userId/exported_plots",
    );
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

  Widget _buildRowList(double screenWidth, int crossAxisCount) {
    if (beds.isEmpty) {
      return const Center(
        child: Text(
          "Chưa có luống nào.\nBấm + để thêm luống mới.",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: beds.map((bed) {
          final bedId = bed.id;
          final gardenName = bed.name.toUpperCase();
          final gardenPlots = plotsByBedId[bedId] ?? [];

          Color borderColor = gardenName == 'A'
              ? Colors.green
              : (gardenName == 'B' ? Colors.orange : Colors.grey);

          return _gardenBlock(
            gardenName,
            gardenPlots,
            crossAxisCount,
            screenWidth,
            borderColor,
            bedId, // truyền thêm bedId
          );
        }).toList(),
      ),
    );
  }

  Widget _gardenBlock(
    String garden,
    List<Plot> plots, // đổi thành List<Plot>
    int crossAxisCount,
    double screenWidth,
    Color borderColor,
    String bedId, // mới
  ) {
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
            itemCount: plots.length,
            itemBuilder: (context, index) =>
                _lotCard(plots[index], screenWidth),
          ),
          const SizedBox(height: 8),
          IconButton(
            icon: const Icon(Icons.add_circle, color: Colors.green, size: 28),
            onPressed: () => _showAddLotForm(bedId: bedId), // truyền bedId
            tooltip: "Thêm lô vào luống $garden",
          ),
        ],
      ),
    );
  }

  Widget _lotCard(Plot plot, double screenWidth) {
    return GestureDetector(
      onTap: () async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('selected_plot_id', plot.id);
        Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
      },
      child: Container(
        padding: EdgeInsets.all(screenWidth < 360 ? 4 : 6),
        decoration: BoxDecoration(
          color: _getLotColor({
            'recommendation_level': 'low',
          }), // tạm thời, sau thêm field thì sửa
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              plot.name,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: screenWidth < 360 ? 12 : 14,
              ),
              textAlign: TextAlign.center,
            ),
            Text(
              "Số Cây: ${plot.treeCount}",
              style: TextStyle(fontSize: screenWidth < 360 ? 10 : 12),
            ),
            Text(
              "Giống: ${plot.variety}",
              style: TextStyle(fontSize: screenWidth < 360 ? 10 : 12),
            ),
            if (plot.status.isNotEmpty)
              Text(
                "Trạng thái: ${plot.status}",
                style: TextStyle(fontSize: screenWidth < 360 ? 10 : 12),
              ),
          ],
        ),
      ),
    );
  }

  void _showAddRowForm() async {
    final nameController = TextEditingController();
    final areaController = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Thêm Luống Mới"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: "Tên luống (A, B, C...)",
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: areaController,
              decoration: const InputDecoration(
                labelText: "Diện tích (vd: 500m²)",
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Hủy"),
          ),
          ElevatedButton(
            onPressed: () {
              final name = nameController.text.trim().toUpperCase();
              if (name.isEmpty ||
                  name.length != 1 ||
                  !RegExp(r'[A-Z]').hasMatch(name)) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Tên luống phải là 1 chữ cái A-Z"),
                  ),
                );
                return;
              }
              Navigator.pop(context, true);
            },
            child: const Text("Thêm"),
          ),
        ],
      ),
    );

    if (result != true) return;

    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('user_id');
    if (userId == null) return;

    final String name = nameController.text.trim().toUpperCase();
    final String area = areaController.text.trim();

    try {
      final response = await http.post(
        Uri.parse("http://${_getHost()}:5000/beds"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "user_id": userId,
          "name": name,
          "area": area.isEmpty ? "Chưa xác định" : area,
        }),
      );

      if (response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Thêm luống $name thành công!"),
            backgroundColor: Colors.green,
          ),
        );
        _loadBedsAndPlots(); // ← quan trọng: reload để thấy luống mới
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Lỗi server: ${response.statusCode}")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Không kết nối được server")),
      );
    }
  }

  // Hiển thị dialog lịch sử
  void _showHistoryDialog() {
    showDialog(
      context: context,
      builder: (context) {
        final screenHeight = MediaQuery.of(context).size.height;
        final screenWidth = MediaQuery.of(context).size.width;
        return Dialog(
          insetPadding: const EdgeInsets.all(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Lịch sử xuất lô",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: screenHeight * 0.7,
                  width: screenWidth * 0.95,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SingleChildScrollView(
                      child: DataTable(
                        columns: const [
                          DataColumn(label: Text('Tên lô')),
                          DataColumn(label: Text('Ngày vào')),
                          DataColumn(label: Text('Ngày xuất')),
                          DataColumn(label: Text('Tỉ lệ')),
                          DataColumn(label: Text('Năng suất')),
                        ],
                        rows: exportHistory.map((lot) {
                          return DataRow(
                            cells: [
                              DataCell(Text(lot['plot_name'] ?? '')),
                              DataCell(Text(lot['date_planted'] ?? '')),
                              DataCell(Text(lot['export_date'] ?? '')),
                              DataCell(
                                Text(lot['yield_ratio']?.toString() ?? ''),
                              ),
                              DataCell(
                                Text(lot['evaluation']?.toString() ?? ''),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAddLotForm({required String bedId}) {
    final nameController = TextEditingController();
    final dateController = TextEditingController();
    final treeCountController = TextEditingController();
    final varietyController = TextEditingController();
    final statusController = TextEditingController();

    // Lấy tên luống để hiển thị đẹp
    String gardenName = "Unknown";
    for (var bed in beds) {
      if (bed.id == bedId) {
        gardenName = bed.name.toUpperCase();
        break;
      }
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          left: 20,
          right: 20,
          top: 25,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Thêm lô mới vào luống $gardenName",
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: "Tên lô (vd: A1, A2)",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: dateController,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: "Ngày trồng (dd/MM/yyyy)",
                  border: OutlineInputBorder(),
                ),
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
              TextField(
                controller: treeCountController,
                decoration: const InputDecoration(
                  labelText: "Số lượng cây",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 15),
              TextField(
                controller: varietyController,
                decoration: const InputDecoration(
                  labelText: "Giống cây",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: statusController,
                decoration: const InputDecoration(
                  labelText: "Trạng thái (mặc định: Đang trồng)",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 25),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Hủy"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                      ),
                      onPressed: () async {
                        final newLot = {
                          "name": nameController.text.trim(),
                          "date_planted": dateController.text,
                          "tree_count":
                              int.tryParse(treeCountController.text) ?? 0,
                          "variety": varietyController.text.trim(),
                          "status": statusController.text.trim().isEmpty
                              ? "Đang trồng"
                              : statusController.text.trim(),
                        };

                        if (newLot['name'].toString().isEmpty ||
                            newLot['date_planted'].toString().isEmpty ||
                            newLot['tree_count'] == 0 ||
                            newLot['variety'].toString().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Vui lòng điền đầy đủ!"),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }

                        final success = await _createPlotOnServer(
                          bedId,
                          newLot,
                        );
                        if (success) {
                          Navigator.pop(context);
                          _loadBedsAndPlots(); // reload toàn bộ hoặc chỉ reload bed đó cũng được
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Thêm lô thành công!"),
                              backgroundColor: Colors.green,
                            ),
                          );
                        }
                      },
                      child: const Text(
                        "Lưu",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Future<bool> _createPlotOnServer(
    String bedId,
    Map<String, dynamic> lot,
  ) async {
    final url = Uri.parse("http://${_getHost()}:5000/plots");
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "bed_id": bedId,
          "name": lot['name'],
          "date_planted": lot['date_planted'],
          "tree_count": lot['tree_count'],
          "variety": lot['variety'],
          "status": lot['status'],
        }),
      );
      return response.statusCode == 201;
    } catch (e) {
      print("Lỗi tạo plot: $e");
      return false;
    }
  }
}
