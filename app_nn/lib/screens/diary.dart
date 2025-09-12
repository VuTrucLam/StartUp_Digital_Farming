import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

class Task {
  String id;
  String activity;
  String detail;
  final String date;

  Task({
    required this.id,
    required this.activity,
    required this.date,
    this.detail = '',
  });
}

class DiaryPage extends StatefulWidget {
  final String plotId;

  const DiaryPage({super.key, required this.plotId});

  @override
  State<DiaryPage> createState() => _DiaryPageState();
}

class _DiaryPageState extends State<DiaryPage> {
  List<Task> tasks = [];
  String searchQuery = '';
  bool isLoading = true;

  // Các controller cho phần thêm nhanh
  String selectedActivity = 'Tưới nước';
  String selectedDetail = '';
  final TextEditingController quantityController = TextEditingController();

  final DateFormat _dateFormatter = DateFormat('dd/MM/yyyy');

  final List<String> activities = ['Tưới nước', 'Bón phân', 'Cắt tỉa', 'Phun thuốc', 'Chuyển bầu'];

  // Map chứa các tùy chọn chi tiết cho mỗi hoạt động
  final Map<String, List<String>> activityDetails = {
    'Tưới nước': ['Nước sạch', 'Nước pha dinh dưỡng', 'Nước tưới tự động'],
    'Bón phân': ['NPK', 'Vi lượng', 'Phân hữu cơ', 'Phân đạm'],
    'Cắt tỉa': ['Cắt lá', 'Cắt cành', 'Tạo hình'],
    'Phun thuốc': ['Thuốc trừ sâu', 'Thuốc trừ nấm', 'Thuốc kích thích'],
    'Chuyển bầu': ['Chỗ có ánh sáng', 'Chỗ râm mát', 'Vị trí khác'],
  };

  final Map<String, String> activityUnits = {
    'Tưới nước': 'lít',
    'Bón phân': 'gram',
    'Cắt tỉa': 'cây',
    'Phun thuốc': 'ml',
    'Chuyển bầu': 'bầu',
  };

  @override
  void initState() {
    super.initState();
    _loadTasks();
    // Khởi tạo detail mặc định cho hoạt động đầu tiên
    selectedDetail = activityDetails['Tưới nước']!.first;
    // Lắng nghe thay đổi của quantityController để thêm đơn vị
    quantityController.addListener(_updateQuantityDisplay);
  }

  @override
  void dispose() {
    quantityController.removeListener(_updateQuantityDisplay);
    quantityController.dispose();
    super.dispose();
  }

  // Hàm cập nhật hiển thị của TextField với đơn vị
  void _updateQuantityDisplay() {
    final text = quantityController.text;
    final unit = activityUnits[selectedActivity]!;
    // Chỉ cập nhật nếu text không đã chứa đơn vị
    if (text.isNotEmpty && !text.endsWith(' $unit')) {
      final numericValue = RegExp(r'^\d*\.?\d*').firstMatch(text)?.group(0) ?? '';
      if (numericValue.isNotEmpty) {
        quantityController.value = TextEditingValue(
          text: '$numericValue $unit',
          selection: TextSelection.collapsed(offset: numericValue.length),
        );
      }
    }
  }

  String _getHost() {
    if (kIsWeb) return 'localhost';
    return '10.0.2.2';
  }

  Future<void> _loadTasks() async {
    setState(() => isLoading = true);
    try {
      final url = Uri.parse("http://${_getHost()}:5000/care_logs/${widget.plotId}");
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final logs = data['care_logs'] as List;
        setState(() {
          tasks = logs
              .map((log) => Task(
                    id: log['id'],
                    activity: log['activity'],
                    detail: log['detail'] ?? '',
                    date: log['date'],
                  ))
              .toList();
          isLoading = false;
        });
      } else {
        setState(() {
          tasks = [];
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        tasks = [];
        isLoading = false;
      });
    }
  }

  Future<void> _addTask() async {
    if (selectedActivity.isEmpty || selectedDetail.isEmpty) return;
    // Tách số lượng từ text, bỏ đơn vị
    final quantityText = quantityController.text;
    final quantity = RegExp(r'^\d*\.?\d*').firstMatch(quantityText)?.group(0) ?? '';
    // Gộp quantity vào detail
    final combinedDetail = quantity.isNotEmpty
        ? '$selectedDetail ($quantity ${activityUnits[selectedActivity]})'
        : selectedDetail;

    final date = _dateFormatter.format(DateTime.now());

    final url = Uri.parse("http://${_getHost()}:5000/care_logs");
    final body = jsonEncode({
      "plot_id": widget.plotId,
      "date": date,
      "activity": selectedActivity,
      "detail": combinedDetail,
    });

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: body,
    );

    if (response.statusCode == 201) {
      quantityController.clear();
      setState(() {
        selectedActivity = activities.first;
        selectedDetail = activityDetails[selectedActivity]!.first;
      });
      _loadTasks();
    }
  }

  Future<void> _deleteTask(Task task) async {
    final url = Uri.parse("http://${_getHost()}:5000/care_logs/${task.id}");
    final response = await http.delete(url);
    if (response.statusCode == 200) {
      _loadTasks();
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredTasks = tasks
        .where((task) =>
            task.activity.toLowerCase().contains(searchQuery.toLowerCase()) ||
            task.detail.toLowerCase().contains(searchQuery.toLowerCase()) ||
            task.date.contains(searchQuery))
        .toList()
      ..sort((a, b) => DateTime.parse(b.date.split('/').reversed.join('-'))
          .compareTo(DateTime.parse(a.date.split('/').reversed.join('-'))));

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 233, 240, 233),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.green[800],
        elevation: 0,
        title: const Text(
          'Sổ Nhật Ký',
          style: TextStyle(
              fontWeight: FontWeight.w800, color: Color.fromARGB(255, 35, 85, 36)),
        ),
      ),
      body: Column(
        children: [
          // Thanh thêm nhanh
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<String>(
                        value: selectedActivity,
                        decoration: InputDecoration(
                          labelText: 'Hoạt động',
                          labelStyle: TextStyle(color: Colors.green[600]),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        items: activities
                            .map((activity) => DropdownMenuItem(
                                  value: activity,
                                  child: Text(activity),
                                ))
                            .toList(),
                        onChanged: (value) => setState(() {
                          selectedActivity = value!;
                          selectedDetail = activityDetails[value]!.first;
                          quantityController.clear();
                        }),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<String>(
                        value: selectedDetail,
                        decoration: InputDecoration(
                          labelText: 'Chi tiết',
                          labelStyle: TextStyle(color: Colors.green[600]),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        items: activityDetails[selectedActivity]!
                            .map((detail) => DropdownMenuItem(
                                  value: detail,
                                  child: Text(detail),
                                ))
                            .toList(),
                        onChanged: (value) => setState(() => selectedDetail = value!),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child: TextField(
                        controller: quantityController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Lượng',
                          labelStyle: TextStyle(color: Colors.green[600]),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _addTask,
                      child: const Text('Thêm'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green[400],
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Tìm kiếm
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4),
            child: TextField(
              onChanged: (value) => setState(() => searchQuery = value),
              decoration: InputDecoration(
                labelText: 'Tìm kiếm (hoạt động, chi tiết hoặc ngày)',
                labelStyle: TextStyle(color: Colors.green[600]),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(color: Colors.green[200]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(color: Colors.green[400]!),
                ),
                prefixIcon: Icon(Icons.search, color: Colors.green[600]),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ),

          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredTasks.isEmpty
                    ? Center(
                        child: Text(
                          tasks.isEmpty ? 'Nhật ký rỗng' : 'Không tìm thấy kết quả',
                          style: TextStyle(
                              fontSize: 20,
                              color: Colors.green[300],
                              fontWeight: FontWeight.w500),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: filteredTasks.length,
                        itemBuilder: (context, index) {
                          final task = filteredTasks[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16)),
                            color: Colors.green[100],
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          task.activity,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 16,
                                            color: Colors.green[900],
                                          ),
                                        ),
                                      ),
                                      Text(
                                        _dateFormatter.format(
                                            DateTime.parse(task.date.split('/').reversed.join('-'))),
                                        style: TextStyle(
                                          fontWeight: FontWeight.w500,
                                          fontSize: 14,
                                          color: Colors.green[700],
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (task.detail.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(left: 8.0, top: 2.0),
                                      child: Text(
                                        "Chi tiết: ${task.detail}",
                                        style: TextStyle(
                                          fontWeight: FontWeight.w500,
                                          fontSize: 14,
                                          color: Colors.green[800],
                                        ),
                                      ),
                                    ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      IconButton(
                                        icon: Icon(Icons.delete, color: Colors.red[400]),
                                        onPressed: () => _deleteTask(task),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}