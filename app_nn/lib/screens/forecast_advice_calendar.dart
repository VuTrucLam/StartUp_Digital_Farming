import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:table_calendar/table_calendar.dart';
import 'package:flutter/foundation.dart';

class ForecastAdviceCalendar extends StatefulWidget {
  final String plotId;
  const ForecastAdviceCalendar({super.key, required this.plotId});

  @override
  State<ForecastAdviceCalendar> createState() => _ForecastAdviceCalendarState();
}

class _ForecastAdviceCalendarState extends State<ForecastAdviceCalendar> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  /// Map lưu dữ liệu đã load theo ngày
  Map<DateTime, List<Map<String, String>>> _adviceEvents = {};

  /// Lấy host (Android emulator: 10.0.2.2, Web: localhost)
  String _getHost() {
    if (kIsWeb) return 'localhost';
    return "10.0.2.2";
  }

  /// Gọi API lấy khuyến nghị cho 1 ngày
  Future<List<Map<String, String>>> _fetchSuggestions(DateTime date) async {
    try {
      final dateStr =
          "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
      final url =
          "http://${_getHost()}:5000/suggestions/plot/${widget.plotId}/date/$dateStr";

      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final suggestions = data["suggestions"] as List;
        return suggestions
            .map((s) => {
                  "message": s["message"].toString(),
                  "action": s["action"].toString(),
                  "time": (s["created_at_str"] ?? "").toString(),
                })
            .toList();
      } else {
        return [
          {
            "message": "❌ Không tải được dữ liệu (${response.statusCode})",
            "time": ""
          }
        ];
      }
    } catch (e) {
      return [
        {"message": "⚠️ Lỗi kết nối: $e", "time": ""}
      ];
    }
  }

  /// Lấy dữ liệu đã load hoặc fetch nếu chưa có
  Future<void> _loadEventsForDay(DateTime day) async {
    final utcDay = DateTime.utc(day.year, day.month, day.day);
    if (!_adviceEvents.containsKey(utcDay)) {
      final events = await _fetchSuggestions(day);
      setState(() {
        _adviceEvents[utcDay] = events;
      });
    }
  }

  List<Map<String, String>> _getEventsForDay(DateTime day) {
    final utcDay = DateTime.utc(day.year, day.month, day.day);
    return _adviceEvents[utcDay] ?? [];
  }

  /// Hiển thị dialog chi tiết khuyến nghị
  /// Hiển thị dialog chi tiết khuyến nghị
void _showSuggestionDialog(DateTime selectedDay) {
  final events = _getEventsForDay(selectedDay);

  showDialog(
    context: context,
    builder: (context) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 400),
          child: Column(
            children: [
              // Header với nút X
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Chi tiết khuyến nghị (${selectedDay.day}/${selectedDay.month}/${selectedDay.year})",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.green[900],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    )
                  ],
                ),
              ),
              const Divider(height: 1),
              // Nội dung có scroll
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(12.0),
                  child: events.isEmpty
                      ? Text(
                          "Chưa có dữ liệu",
                          style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Hàng header
                            Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    "Thời gian",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 5,
                                  child: Text(
                                    "Cảnh báo",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 4,
                                  child: Text(
                                    "Khuyến nghị",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 16, thickness: 1),
                            // Các hàng dữ liệu
                            ...events.map(
                              (e) => Padding(
                                padding: const EdgeInsets.only(bottom: 8.0),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        e["time"] ?? "",
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[700],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      flex: 5,
                                      child: Text(
                                        e["message"] ?? "",
                                        style: const TextStyle(fontSize: 14),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      flex: 4,
                                      child: Text(
                                        e["action"] ?? "",
                                        style: const TextStyle(fontSize: 14),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ).toList(),
                          ],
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

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.0),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 2,
            blurRadius: 5,
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Row(
            children: [
              const Icon(Icons.calendar_month, color: Colors.green, size: 24),
              const SizedBox(width: 8),
              Text(
                'Lịch Dự Đoán & Khuyên Nghị',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.green[800],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // TableCalendar
          TableCalendar(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            eventLoader: _getEventsForDay,
            calendarStyle: CalendarStyle(
              todayDecoration: BoxDecoration(
                color: Colors.green[200],
                shape: BoxShape.circle,
              ),
              selectedDecoration: BoxDecoration(
                color: Colors.green[700],
                shape: BoxShape.circle,
              ),
              markerDecoration: const BoxDecoration(
                color: Colors.orange,
                shape: BoxShape.circle,
              ),
            ),
            onDaySelected: (selectedDay, focusedDay) async {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });

              // Load dữ liệu nếu chưa có
              await _loadEventsForDay(selectedDay);

              // Hiển thị dialog chi tiết
              _showSuggestionDialog(selectedDay);
            },
          ),
        ],
      ),
    );
  }
}
