import 'package:flutter/material.dart';

// Mô hình Task
class Task {
  String title;
  String note;
  final DateTime date;

  Task({
    required this.title,
    required this.date,
    this.note = '',
  });
}

// Mô hình DiaryEntry
class DiaryEntry {
  final DateTime date;
  List<Task> tasks;

  DiaryEntry({
    required this.date,
    required this.tasks,
  });
}

class DiaryPage extends StatefulWidget {
  const DiaryPage({super.key});

  @override
  State<DiaryPage> createState() => _DiaryPageState();
}

class _DiaryPageState extends State<DiaryPage> {
  List<DiaryEntry> entries = [];
  String searchQuery = '';

  @override
  Widget build(BuildContext context) {
    // Lọc và sắp xếp entries dựa trên tìm kiếm
    final filteredEntries = entries
        .where((entry) => entry.tasks.any((task) {
              final query = searchQuery.toLowerCase();
              return task.title.toLowerCase().contains(query) ||
                  task.note.toLowerCase().contains(query) ||
                  "${task.date.day}/${task.date.month}/${task.date.year}".contains(query);
            }))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 233, 240, 233), 
      appBar: AppBar(
        title: const Text(
          'Sổ Nhật Ký',
          style: TextStyle(fontWeight: FontWeight.w800, color: Color.fromARGB(255, 35, 85, 36)), 
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.green[800],
        elevation: 0,
        shape: null,
        actions: [
          ElevatedButton.icon(
            onPressed: () => _showAddTaskDialog(context),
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
            child: filteredEntries.isEmpty
                ? Center(
                    child: Text(
                      entries.isEmpty ? 'Nhật ký rỗng' : 'Không tìm thấy kết quả',
                      style: TextStyle(fontSize: 20, color: Colors.green[300], fontWeight: FontWeight.w500),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: filteredEntries.length,
                    itemBuilder: (context, index) {
                      final entry = filteredEntries[index];
                      final filteredTasks = entry.tasks.where((task) {
                        final query = searchQuery.toLowerCase();
                        return task.title.toLowerCase().contains(query) ||
                            task.note.toLowerCase().contains(query) ||
                            "${task.date.day}/${task.date.month}/${task.date.year}".contains(query);
                      }).toList();
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ...filteredTasks.map((task) => _taskItem(entry, task)).toList(),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _taskItem(DiaryEntry entry, Task task) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                  "${task.date.day}/${task.date.month}/${task.date.year}",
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
                padding: const EdgeInsets.only(left: 8.0, top: 4.0),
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
                  icon: Icon(Icons.edit, color: Colors.blue[400]),
                  onPressed: () => _showEditTaskDialog(context, entry, task),
                ),
                IconButton(
                  icon: Icon(Icons.delete, color: Colors.red[400]),
                  onPressed: () {
                    setState(() {
                      entry.tasks.remove(task);
                      if (entry.tasks.isEmpty) {
                        entries.remove(entry);
                      }
                    });
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showAddTaskDialog(BuildContext context) {
    _showTaskDialog(context, isEdit: false);
  }

  void _showEditTaskDialog(BuildContext context, DiaryEntry entry, Task existingTask) {
    _showTaskDialog(context, isEdit: true, existingEntry: entry, existingTask: existingTask);
  }

  void _showTaskDialog(BuildContext context,
      {required bool isEdit, DiaryEntry? existingEntry, Task? existingTask}) {
    final TextEditingController titleController = TextEditingController(text: isEdit ? existingTask?.title : '');
    final TextEditingController noteController = TextEditingController(text: isEdit ? existingTask?.note : '');
    DateTime selectedDate = isEdit ? existingEntry!.date : DateTime.now();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text(
                isEdit ? 'Sửa Hoạt Động' : 'Thêm Hoạt Động Mới',
                style: TextStyle(color: Colors.green[800]),
              ),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              backgroundColor: Colors.grey[200], 
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () async {
                        final DateTime? picked = await showDatePicker(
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
                        'Ngày: ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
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
                  onPressed: () {
                    if (titleController.text.isNotEmpty) {
                      final newTask = Task(
                        title: titleController.text,
                        note: noteController.text,
                        date: selectedDate,
                      );
                      setState(() {
                        if (isEdit && existingEntry != null && existingTask != null) {
                          final index = existingEntry.tasks.indexOf(existingTask);
                          if (index != -1) {
                            existingEntry.tasks[index] = newTask;
                            if (existingEntry.date != selectedDate) {
                              existingEntry.tasks.removeAt(index);
                              if (existingEntry.tasks.isEmpty) {
                                entries.remove(existingEntry);
                              }
                              final normalizedDate =
                                  DateTime(selectedDate.year, selectedDate.month, selectedDate.day);
                              var targetEntry = entries.firstWhere(
                                (e) =>
                                    e.date.year == normalizedDate.year &&
                                    e.date.month == normalizedDate.month &&
                                    e.date.day == normalizedDate.day,
                                orElse: () {
                                  final newEntry = DiaryEntry(date: normalizedDate, tasks: []);
                                  entries.add(newEntry);
                                  return newEntry;
                                },
                              );
                              targetEntry.tasks.add(newTask);
                            }
                          }
                        } else {
                          final normalizedDate =
                              DateTime(selectedDate.year, selectedDate.month, selectedDate.day);
                          var targetEntry = entries.firstWhere(
                            (e) =>
                                e.date.year == normalizedDate.year &&
                                e.date.month == normalizedDate.month &&
                                e.date.day == normalizedDate.day,
                            orElse: () {
                              final newEntry = DiaryEntry(date: normalizedDate, tasks: []);
                              entries.add(newEntry);
                              return newEntry;
                            },
                          );
                          targetEntry.tasks.add(newTask);
                          searchQuery = ''; 
                        }
                      });
                      Navigator.of(context).pop();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[400],
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  child: Text(isEdit ? 'Lưu thay đổi' : 'Thêm', style: const TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }
}