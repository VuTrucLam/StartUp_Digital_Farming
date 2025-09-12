import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class LoPage extends StatefulWidget {
  const LoPage({super.key});

  @override
  State<LoPage> createState() => _LoPageState();
}

class _LoPageState extends State<LoPage> {
  List<Map<String, dynamic>> lots = [];

  @override
  void initState() {
    super.initState();
    _loadLotsFromServer();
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
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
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
                        lastDate: DateTime(now.year + 5));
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
<<<<<<< HEAD
                            "date_planted": datePlantedController.text,
=======
                            "date_planted": dateController.text,
>>>>>>> origin/main
                            "tree_count":
                                int.tryParse(treeCountController.text) ?? 0,
                            "variety": varietyController.text,
                            "status": statusController.text,
                          };

                          if (_validateInput(newLot)) {
                            bool success =
                                await _createLotOnServer(newLot);
                            if (success) {
                              setState(() {
                                lots.add(newLot);
                              });
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(
                                const SnackBar(
                                  content: Text("Thêm lô thành công!"),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            } else {
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(
                                const SnackBar(
                                  content: Text(
                                      "Lỗi khi thêm lô trên server!"),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          } else {
                            ScaffoldMessenger.of(context)
                                .showSnackBar(
                              const SnackBar(
                                content: Text(
<<<<<<< HEAD
                                  "Vui lòng điền đầy đủ thông tin hợp lệ!",
                                ),
=======
                                    "Vui lòng điền đầy đủ thông tin hợp lệ!"),
>>>>>>> origin/main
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

  void _showHistoryDialog() {
    final exportedLots = lots
        .where((lot) => lot["status"] == "Đã xuất")
        .toList();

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
                      "Lịch sử lô đã xuất",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    )
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: screenHeight * 0.7,
                  width: screenWidth * 0.9,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SingleChildScrollView(
                      child: DataTable(
                        columns: const [
                          DataColumn(label: Text('Tên lô')),
                          DataColumn(label: Text('Ngày vào')),
                          DataColumn(label: Text('Số cây')),
                          DataColumn(label: Text('Giống')),
                          DataColumn(label: Text('Trạng thái')),
                        ],
                        rows: exportedLots
                            .map(
                              (lot) => DataRow(cells: [
                                DataCell(Text(lot['name'] ?? '')),
                                DataCell(Text(lot['date_planted'] ?? '')),
                                DataCell(Text(lot['tree_count'].toString())),
                                DataCell(Text(lot['variety'] ?? '')),
                                DataCell(Text(lot['status'] ?? '')),
                              ]),
                            )
                            .toList(),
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

  Widget _buildLotCard(Map<String, dynamic> lot, int index) {
<<<<<<< HEAD
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      child: ListTile(
        title: Text(
          lot["name"],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Ngày vào: ${lot["date_planted"]}"),
            Text("Số lượng cây: ${lot["tree_count"]}"),
            Text("Loại giống: ${lot["variety"]}"),
            Text("Trạng thái: ${lot["status"]}"),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: () async {
            String plotId = lot["_id"] ?? "";
            bool success = await _deleteLotFromServer(plotId);
            if (success) {
              setState(() {
                lots.removeAt(index);
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Xóa lô thành công"),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
        ),
        onTap: () async {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('selected_plot_id', lot["_id"] ?? "");
          Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
        },
=======
    return GestureDetector(
      onTap: () async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('selected_plot_id', lot["_id"] ?? "");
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
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 6),
              Text("Ngày vào: ${lot["date_planted"]}"),
              Text("Cây: ${lot["tree_count"]}"),
              Text("Giống: ${lot["variety"]}"),
              Text("Trạng thái: ${lot["status"]}"),
              Expanded(child: Container()), // thay Spacer() để tránh overflow
              Align(
                alignment: Alignment.bottomRight,
                child: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () async {
                    String plotId = lot["_id"] ?? "";
                    bool success = await _deleteLotFromServer(plotId);
                    if (success) {
                      setState(() {
                        lots.removeAt(index);
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Xóa lô thành công"),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ),
>>>>>>> origin/main
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    int crossAxisCount = (screenWidth ~/ 200).clamp(1, 4);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Quản lý Lô"),
        backgroundColor: Colors.green,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Lịch sử lô',
            onPressed: _showHistoryDialog,
          ),
          IconButton(
            icon: const Icon(Icons.home),
<<<<<<< HEAD
            onPressed: () => Navigator.pushNamedAndRemoveUntil(
              context,
              '/home',
              (route) => false,
            ),
=======
>>>>>>> origin/main
            tooltip: 'Về trang chủ',
            onPressed: () => Navigator.pushNamedAndRemoveUntil(
                context, '/home', (route) => false),
          ),
        ],
      ),
      body: lots.isEmpty
          ? const Center(child: Text("Chưa có lô nào, hãy thêm mới."))
          : GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,   // 2 cột thay vì 3
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.9, // card cao hơn
              ),
              itemCount: lots.length,
              itemBuilder: (context, index) {
                return _buildLotCard(lots[index], index);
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
