import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

class ForecastAdviceCalendar extends StatefulWidget {
  const ForecastAdviceCalendar({super.key});

  @override
  State<ForecastAdviceCalendar> createState() => _ForecastAdviceCalendarState();
}

class _ForecastAdviceCalendarState extends State<ForecastAdviceCalendar> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  Map<DateTime, List<String>> _adviceEvents = {};

  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _generateRandomEvents(); // lần đầu
    // Cập nhật dữ liệu sensor mỗi phút
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      _generateRandomEvents();
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  // Giả lập random dữ liệu sensor (dùng logic tương tự environment.dart)
  void _generateRandomEvents() {
    final random = math.Random();
    final now = DateTime.now();

    Map<DateTime, List<String>> newEvents = {};

    for (int i = 0; i < 7; i++) { // tạo khuyến nghị cho 7 ngày tới
      final day = DateTime.utc(now.year, now.month, now.day + i);

      double temp = 24 + random.nextDouble() * 4; // 24-28
      double humidity = 70 + random.nextDouble() * 10; // 70-80
      double ph = 6.0 + random.nextDouble() * 0.5; // 6.0-6.5

      List<String> advice = [];

      // giống getDynamicSuggestion trong environment.dart
      if (temp < 24) advice.add("🌡️ Nhiệt độ thấp: ${temp.toStringAsFixed(1)}°C");
      else if (temp > 28) advice.add("🌡️ Nhiệt độ cao: ${temp.toStringAsFixed(1)}°C");
      else advice.add("🌡️ Nhiệt độ lý tưởng: ${temp.toStringAsFixed(1)}°C");

      if (humidity < 70) advice.add("💧 Độ ẩm thấp: ${humidity.toStringAsFixed(1)}%");
      else if (humidity > 80) advice.add("💧 Độ ẩm cao: ${humidity.toStringAsFixed(1)}%");
      else advice.add("💧 Độ ẩm lý tưởng: ${humidity.toStringAsFixed(1)}%");

      if (ph < 6.0) advice.add("⚡ pH thấp: ${ph.toStringAsFixed(2)}");
      else if (ph > 6.5) advice.add("⚡ pH cao: ${ph.toStringAsFixed(2)}");
      else advice.add("⚡ pH lý tưởng: ${ph.toStringAsFixed(2)}");

      newEvents[day] = advice;
    }

    setState(() {
      _adviceEvents = newEvents;
    });
  }

  List<String> _getEventsForDay(DateTime day) {
    return _adviceEvents[DateTime.utc(day.year, day.month, day.day)] ?? [];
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
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });

              final events = _getEventsForDay(selectedDay);
              if (events.isNotEmpty) {
                showModalBottomSheet(
                  context: context,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                  ),
                  builder: (context) {
                    return Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Chi tiết khuyến nghị (${selectedDay.day}/${selectedDay.month})",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: Colors.green[900],
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...events.map((e) => Padding(
                                padding: const EdgeInsets.only(bottom: 8.0),
                                child: Text("• $e",
                                    style: const TextStyle(fontSize: 14)),
                              )),
                        ],
                      ),
                    );
                  },
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
