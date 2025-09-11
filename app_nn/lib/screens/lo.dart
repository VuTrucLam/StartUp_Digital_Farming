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

  /// Lấy màu lô dựa trên mức độ khuyến nghị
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

  /// Load lots từ server và gọi API suggestions để xác định mức độ cảnh báo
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

        // Lấy khuyến nghị cho từng lô và ngày hiện tại
        for (var lot in loadedLots) {
          String plotId = lot["_id"] ?? "";
          final todayStr =
              "${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2,'0')}-${DateTime.now().day.toString().padLeft(2,'0')}";
          final suggestionUrl = Uri.parse(
              "http://${_getHost()}:5000/suggestions/plot/$plotId/date/$todayStr");
          try {
            final suggestionResp = await http.get(suggestionUrl);
            if (suggestionResp.statusCode == 200) {
              final suggestionData = jsonDecode(suggestionResp.body);
              final suggestions = suggestionData["suggestions"] as List;

              // Xác định mức độ ưu tiên cao nhất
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

  Future<bool> _deleteLotFromServer(String plotId) async {
    final url = Uri.parse("http://${_getHost()}:5000/plots/$plotId");
    try {
      final response = await http.delete(url);
      return response.statusCode == 200;
    } catch (e) {
      print("Lỗi khi xóa lô: $e");
      return false;
    }
  }

  void _showAddLotForm(BuildContext context) {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController datePlantedController = TextEditingController();
    final TextEditingController treeCountController = TextEditingController();
    final TextEditingController varietyController = TextEditingController();
    final TextEditingController statusController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)),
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
                  controller: datePlantedController,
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
                      datePlantedController.text = _formatDate(picked);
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
                            "date_planted": datePlantedController.text,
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
                                  content:
                                      Text("Lỗi khi thêm lô trên server!"),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                    "Vui lòng điền đầy đủ thông tin hợp lệ!"),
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

  Widget _buildLotCard(Map<String, dynamic> lot, int index) {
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
              const Spacer(),
              // Align(
              //   alignment: Alignment.bottomRight,
              //   child: IconButton(
              //     icon: const Icon(Icons.delete, color: Colors.red),
              //     onPressed: () async {
              //       String plotId = lot["_id"] ?? "";
              //       bool success = await _deleteLotFromServer(plotId);
              //       if (success) {
              //         setState(() {
              //           lots.removeAt(index);
              //         });
              //         ScaffoldMessenger.of(context).showSnackBar(
              //           const SnackBar(
              //             content: Text("Xóa lô thành công"),
              //             backgroundColor: Colors.red,
              //           ),
              //         );
              //       }
              //     },
              //   ),
              // ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Quản lý Lô"),
        backgroundColor: Colors.green,
        actions: [
          IconButton(
            icon: const Icon(Icons.home),
            onPressed: () => Navigator.pushNamedAndRemoveUntil(
                context, '/home', (route) => false),
            tooltip: 'Về trang chủ',
          ),
        ],
      ),
      body: lots.isEmpty
          ? const Center(child: Text("Chưa có lô nào, hãy thêm mới."))
          : GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 1.5,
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
