import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'profile.dart'; // ✅ import ProfilePage

class LoPage extends StatefulWidget {
  const LoPage({super.key});

  @override
  State<LoPage> createState() => _LoPageState();
}

class _LoPageState extends State<LoPage> {
  List<Map<String, dynamic>> lots = [];
  List<Map<String, dynamic>> exportHistory = [];
  String? _username; // ✅ lưu username

  @override
  void initState() {
    super.initState();
    _loadLotsFromServer();
    _loadExportHistory();
    _loadUserInfo(); // ✅ load username
  }

  Future<void> _loadUserInfo() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _username = prefs.getString('username') ?? "Người dùng";
    });
  }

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

  String _getHost() {
    if (kIsWeb) return 'localhost';
    return '10.0.2.2';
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

  Future<void> _loadLotsFromServer() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('user_id');
    if (userId == null) return;

    final url = Uri.parse("http://${_getHost()}:5000/plots/$userId");
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        List<Map<String, dynamic>> loadedLots =
            List<Map<String, dynamic>>.from(data['plots']);

        for (var lot in loadedLots) {
          String plotId = lot["_id"] ?? "";
          final todayStr =
              "${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}";
          final suggestionUrl = Uri.parse(
              "http://${_getHost()}:5000/suggestions/plot/$plotId/date/$todayStr");

          try {
            final suggestionResp = await http.get(suggestionUrl);
            if (suggestionResp.statusCode == 200) {
              final suggestionData = jsonDecode(suggestionResp.body);
              final suggestions = suggestionData["suggestions"] as List;

              String level = "low";
              for (var s in suggestions) {
                if (s["priority"] == "high") {
                  level = "high";
                  break;
                } else if (s["priority"] == "medium") {
                  level = "medium";
                }
              }
              lot["recommendation_level"] = level;
            } else {
              lot["recommendation_level"] = "low";
            }
          } catch (e) {
            lot["recommendation_level"] = "low";
          }
        }

        setState(() {
          lots = loadedLots;
        });
      } else {
        print("Lỗi load lots: ${response.body}");
      }
    } catch (e) {
      print("Lỗi kết nối server: $e");
    }
  }

  Future<bool> _createLotOnServer(Map<String, dynamic> lot) async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('user_id');
    if (userId == null) return false;

    final url = Uri.parse("http://${_getHost()}:5000/plots");
    final body = {
      "user_id": userId,
      "name": lot['name'],
      "date_planted": lot['date_planted'],
      "expected_harvest": lot['expected_harvest'] ?? "",
      "tree_count": lot['tree_count'],
      "variety": lot['variety'],
      "status": lot['status'],
    };

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );
      if (response.statusCode == 201) return true;
      print("Lỗi khi thêm lô: ${response.body}");
      return false;
    } catch (e) {
      print("Lỗi kết nối server: $e");
      return false;
    }
  }

  void _showAddLotForm(BuildContext context) {
    final nameController = TextEditingController();
    final dateController = TextEditingController();
    final treeCountController = TextEditingController();
    final varietyController = TextEditingController();
    final statusController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 25,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(
                  child: Text(
                    "Thêm Lô Mới",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: "Tên lô",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: dateController,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: "Ngày vào (dd/MM/yyyy)",
                    border: OutlineInputBorder(),
                  ),
                  onTap: () async {
                    final now = DateTime.now();
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: now,
                      firstDate: DateTime(now.year - 5),
                      lastDate: DateTime(now.year + 5),
                    );
                    if (picked != null) {
                      dateController.text = _formatDate(picked);
                    }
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
                    labelText: "Loại giống",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: statusController,
                  decoration: const InputDecoration(
                    labelText: "Trạng thái",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: const Text("Hủy"),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                        ),
                        onPressed: () async {
                          final newLot = {
                            "name": nameController.text,
                            "date_planted": dateController.text,
                            "tree_count":
                                int.tryParse(treeCountController.text) ?? 0,
                            "variety": varietyController.text,
                            "status": statusController.text,
                          };
                          if (_validateInput(newLot)) {
                            bool success = await _createLotOnServer(newLot);
                            if (success) {
                              setState(() {
                                lots.add(newLot);
                              });
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Thêm lô thành công!"),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Lỗi khi thêm lô trên server!"),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  "Vui lòng điền đầy đủ thông tin hợp lệ!",
                                ),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                        child: const Text("Lưu thông tin"),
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

  Future<void> _loadExportHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('user_id');
    if (userId == null) return;

    final url =
        Uri.parse("http://${_getHost()}:5000/user/$userId/exported_plots");
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          exportHistory = List<Map<String, dynamic>>.from(data);
        });
      } else {
        print("Lỗi load export history: ${response.body}");
      }
    } catch (e) {
      print("Lỗi kết nối export history: $e");
    }
  }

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
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
                                  Text(lot['yield_ratio']?.toString() ?? '')),
                              DataCell(
                                  Text(lot['evaluation']?.toString() ?? '')),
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

  Widget _buildLotCard(Map<String, dynamic> lot) {
    return GestureDetector(
      onTap: () async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('selected_plot_id', lot["_id"] ?? "");
        await prefs.setString('selected_plot_name', lot["name"] ?? "");
        Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
      },
      child: Card(
        color: _getLotColor(lot),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                lot["name"],
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 6),
              Text("Ngày vào: ${lot["date_planted"]}"),
              Text("Cây: ${lot["tree_count"]}"),
              Text("Giống: ${lot["variety"]}"),
              Text("Trạng thái: ${lot["status"]}"),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    int crossAxisCount = (screenWidth ~/ 200).clamp(1, 4);

    List<Map<String, dynamic>> unexportedLots =
        lots.where((lot) => lot["status"] != "Đã xuất").toList();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Expanded(
              child: Text("Quản lý Lô"),
            ),
            if (_username != null) ...[
              Text(
                _username!,
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w500),
              ),
              IconButton(
                icon: const Icon(Icons.account_circle),
                tooltip: 'Trang cá nhân',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => ProfilePage()),
                  );
                },
              ),
            ],
          ],
        ),
        backgroundColor: Colors.green,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Lịch sử lô',
            onPressed: _showHistoryDialog,
          ),
          IconButton(
            icon: const Icon(Icons.home),
            tooltip: 'Về trang chủ',
            onPressed: () => Navigator.pushNamedAndRemoveUntil(
              context,
              '/home',
              (route) => false,
            ),
          ),
        ],
      ),
      body: unexportedLots.isEmpty
          ? const Center(child: Text("Chưa có lô nào chưa xuất, hãy thêm mới."))
          : GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 1.5,
              ),
              itemCount: unexportedLots.length,
              itemBuilder: (context, index) {
                return _buildLotCard(unexportedLots[index]);
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green,
        onPressed: () => _showAddLotForm(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
