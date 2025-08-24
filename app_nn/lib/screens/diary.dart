import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart'; // thêm intl

// Mô hình Task
class Task {
  String id; // id từ server
  String title;
  String note;
  final String date;

  Task({
    required this.id,
    required this.title,
    required this.date,
    this.note = '',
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

  final DateFormat _dateFormatter = DateFormat('dd/MM/yyyy'); // formatter

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  @override
  void didUpdateWidget(covariant DiaryPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.plotId != widget.plotId) {
      _loadTasks();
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
                    title: log['activity'],
                    note: log['detail'] ?? '',
                    date: log['date'], // server trả về dd/MM/yyyy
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

  Future<void> _addOrEditTask({Task? existingTask}) async {
    final titleController = TextEditingController(text: existingTask?.title ?? '');
    final noteController = TextEditingController(text: existingTask?.note ?? '');
    DateTime selectedDate = existingTask != null
        ? DateTime.parse(existingTask.date.split('/').reversed.join('-'))
        : DateTime.now();

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            backgroundColor: Colors.grey[200],
            title: Text(
              existingTask != null ? 'Sửa Hoạt Động' : 'Thêm Hoạt Động Mới',
              style: TextStyle(color: Colors.green[800]),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ElevatedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setStateDialog(() => selectedDate = picked);
                      }
                    },
                    icon: Icon(Icons.calendar_today, color: Colors.white),
                    label: Text(
                      'Ngày: ${_dateFormatter.format(selectedDate)}',
                      style: const TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green[400],
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: titleController,
                    decoration: InputDecoration(
                      labelText: 'Tiêu đề',
                      labelStyle: TextStyle(color: Colors.green[600]),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.green[400]!),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: noteController,
                    decoration: InputDecoration(
                      labelText: 'Chi tiết',
                      labelStyle: TextStyle(color: Colors.green[600]),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.green[400]!),
                      ),
                    ),
                    maxLines: 3,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text('Hủy', style: TextStyle(color: Colors.red[400])),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (titleController.text.isEmpty) return;
                  final formattedDate = _dateFormatter.format(selectedDate);
                  if (existingTask == null) {
                    // Thêm mới
                    final url = Uri.parse("http://${_getHost()}:5000/care_logs");
                    final body = jsonEncode({
                      "plot_id": widget.plotId,
                      "date": formattedDate,
                      "activity": titleController.text,
                      "detail": noteController.text,
                    });
                    final response = await http.post(
                      url,
                      headers: {"Content-Type": "application/json"},
                      body: body,
                    );
                    if (response.statusCode == 201) {
                      _loadTasks();
                      Navigator.pop(context);
                    }
                  } else {
                    // Sửa
                    final url =
                        Uri.parse("http://${_getHost()}:5000/care_logs/${existingTask.id}");
                    final body = jsonEncode({
                      "date": formattedDate,
                      "activity": titleController.text,
                      "detail": noteController.text,
                    });
                    final response = await http.put(
                      url,
                      headers: {"Content-Type": "application/json"},
                      body: body,
                    );
                    if (response.statusCode == 200) {
                      _loadTasks();
                      Navigator.pop(context);
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[400],
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                child: Text(existingTask != null ? 'Lưu thay đổi' : 'Thêm',
                    style: const TextStyle(color: Colors.white)),
              ),
            ],
          );
        },
      ),
    );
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
            task.title.toLowerCase().contains(searchQuery.toLowerCase()) ||
            task.note.toLowerCase().contains(searchQuery.toLowerCase()) ||
            task.date.contains(searchQuery))
        .toList()
      ..sort((a, b) => DateTime.parse(b.date.split('/').reversed.join('-'))
          .compareTo(DateTime.parse(a.date.split('/').reversed.join('-'))));

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 233, 240, 233),
      appBar: AppBar(
        title: const Text(
          'Sổ Nhật Ký',
          style: TextStyle(
              fontWeight: FontWeight.w800, color: Color.fromARGB(255, 35, 85, 36)),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.green[800],
        elevation: 0,
        actions: [
          ElevatedButton.icon(
            onPressed: () => _addOrEditTask(),
            icon: const Icon(Icons.add, color: Colors.white),
            label: const Text("Thêm hoạt động", style: TextStyle(color: Colors.white)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green[400],
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              onChanged: (value) => setState(() => searchQuery = value),
              decoration: InputDecoration(
                labelText: 'Tìm kiếm (tiêu đề, chi tiết hoặc ngày)',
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
                                          task.title,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 16,
                                            color: Colors.green[900],
                                          ),
                                        ),
                                      ),
                                      Text(
                                        _dateFormatter.format(
                                          DateTime.parse(task.date.split('/').reversed.join('-'))
                                        ),
                                        style: TextStyle(
                                          fontWeight: FontWeight.w500,
                                          fontSize: 14,
                                          color: Colors.green[700],
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (task.note.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                          left: 8.0, top: 4.0),
                                      child: Text(
                                        "Chi tiết: ${task.note}",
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
                                        icon: Icon(Icons.edit,
                                            color: Colors.blue[400]),
                                        onPressed: () =>
                                            _addOrEditTask(existingTask: task),
                                      ),
                                      IconButton(
                                        icon: Icon(Icons.delete,
                                            color: Colors.red[400]),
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
