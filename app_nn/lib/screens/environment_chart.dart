import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:async';
import 'dart:math' as math;
import 'package:intl/intl.dart';

class EnvironmentChart extends StatefulWidget {
  final IconData icon;
  final String label;
  final String unit;
  final List<List<double>> initialData; // 1-3 line
  final Color color;

  const EnvironmentChart({
    super.key,
    required this.icon,
    required this.label,
    required this.unit,
    required this.initialData,
    this.color = Colors.blue,
  });

  @override
  State<EnvironmentChart> createState() => _EnvironmentChartState();
}

class _EnvironmentChartState extends State<EnvironmentChart> {
  late List<List<double>> data;
  late List<DateTime> timestamps; // Store timestamps for data points
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    data = widget.initialData.map((list) => list.map((e) => e.toDouble()).toList()).toList();
    // Initialize timestamps for 7 days, 3 times per day
    timestamps = _generateTimestamps();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) => _updateRandomData());
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  List<DateTime> _generateTimestamps() {
    List<DateTime> times = [];
    DateTime now = DateTime.now();
    for (int day = 6; day >= 0; day--) {
      for (int timeSlot = 0; timeSlot < 3; timeSlot++) {
        times.add(now.subtract(Duration(days: day, hours: 8 * (2 - timeSlot))));
      }
    }
    return times.reversed.toList(); // Oldest to newest
  }

  void _updateRandomData() {
    setState(() {
      for (int i = 0; i < data.length; i++) {
        double newValue;
        if (widget.label == 'NPK') {
          if (i == 0) newValue = 20 + math.Random().nextDouble() * 80;
          else if (i == 1) newValue = 10 + math.Random().nextDouble() * 40;
          else newValue = 20 + math.Random().nextDouble() * 80;
        } else if (widget.label == 'Nhiệt độ') {
          newValue = 24 + math.Random().nextDouble() * 4;
        } else if (widget.label == 'Độ ẩm') {
          newValue = 70 + math.Random().nextDouble() * 10;
        } else if (widget.label == 'pH đất') {
          newValue = 6.0 + math.Random().nextDouble() * 0.5;
        } else {
          newValue = math.Random().nextDouble() * 100;
        }

        data[i].add(newValue);
        if (data[i].length > 21) data[i].removeAt(0); // Keep 21 points (7 days * 3 times/day)
      }
      timestamps.add(DateTime.now());
      if (timestamps.length > 21) timestamps.removeAt(0);
    });
  }

  double _safeValue(int lineIndex, int spotIndex) {
    if (lineIndex < data.length && spotIndex < data[lineIndex].length) {
      return data[lineIndex][spotIndex];
    }
    return 0;
  }

  double _getMinY() {
    switch (widget.label) {
      case 'Nhiệt độ':
        return 0;
      case 'Độ ẩm':
        return 0;
      case 'pH đất':
        return 0;
      case 'NPK':
        return 0;
      default:
        return 0;
    }
  }

  double _getMaxY() {
    switch (widget.label) {
      case 'Nhiệt độ':
        return 100;
      case 'Độ ẩm':
        return 100;
      case 'pH đất':
        return 14;
      case 'NPK':
        return 100;
      default:
        return 100;
    }
  }

  double _getYInterval() {
    switch (widget.label) {
      case 'Nhiệt độ':
        return 20;
      case 'Độ ẩm':
        return 20;
      case 'pH đất':
        return 2;
      case 'NPK':
        return 20;
      default:
        return 10;
    }
  }

  @override
  Widget build(BuildContext context) {
    double currentN = _safeValue(0, data[0].length - 1);
    double currentP = data.length > 1 ? _safeValue(1, data[1].length - 1) : 0;
    double currentK = data.length > 2 ? _safeValue(2, data[2].length - 1) : 0;

    final colors = [Colors.red, Colors.green, Colors.blue];

    return Container(
      padding: const EdgeInsets.all(8),
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: widget.color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 3, spreadRadius: 1),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(widget.icon, color: widget.color, size: 20),
              const SizedBox(width: 6),
              Text(
                widget.label,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: widget.color,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 120,
            child: LineChart(
              LineChartData(
                minY: _getMinY(),
                maxY: _getMaxY(),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: _getYInterval(),
                      reservedSize: 28,
                      getTitlesWidget: (value, meta) => Text(
                        value.toInt().toString(),
                        style: const TextStyle(fontSize: 9),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 3, // Show every 3rd point (once per day)
                      getTitlesWidget: (value, meta) {
                        int index = value.toInt();
                        if (index >= 0 && index < timestamps.length && index % 3 == 0) {
                          return Text(
                            DateFormat('dd/MM').format(timestamps[index]),
                            style: const TextStyle(fontSize: 9),
                          );
                        }
                        return const Text('');
                      },
                    ),
                  ),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: true),
                gridData: FlGridData(show: true),
                lineBarsData: List.generate(data.length, (i) {
                  return LineChartBarData(
                    spots: data[i].asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value)).toList(),
                    isCurved: true,
                    color: widget.label == 'NPK' ? colors[i] : widget.color,
                    barWidth: 1.5,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                        radius: 2, // Small dot size
                        color: widget.label == 'NPK' ? colors[index] : widget.color,
                        strokeWidth: 0.5,
                        strokeColor: Colors.black.withOpacity(0.3),
                      ),
                    ),
                  );
                }),
                lineTouchData: LineTouchData(
                  enabled: true,
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (_) => Colors.black.withOpacity(0.7), // Updated to use getTooltipColor
                    getTooltipItems: (List<LineBarSpot> touchedSpots) {
                      return touchedSpots.map((spot) {
                        final index = spot.x.toInt();
                        final time = index < timestamps.length
                            ? DateFormat('dd/MM HH:mm').format(timestamps[index])
                            : '';
                        final value = spot.y.toStringAsFixed(2);
                        final label = widget.label == 'NPK'
                            ? (spot.barIndex == 0 ? 'N' : spot.barIndex == 1 ? 'P' : 'K')
                            : widget.label;
                        return LineTooltipItem(
                          '$label: $value ${widget.unit}\n$time',
                          const TextStyle(color: Colors.white, fontSize: 12),
                        );
                      }).toList();
                    },
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          if (widget.label == 'NPK')
            Text(
              "N: ${currentN.toStringAsFixed(1)}, P: ${currentP.toStringAsFixed(1)}, K: ${currentK.toStringAsFixed(1)} mg/kg",
              style: const TextStyle(fontSize: 12),
            )
          else
            Text(
              "Hiện tại: ${_safeValue(0, data[0].length - 1).toStringAsFixed(2)} ${widget.unit}",
              style: const TextStyle(fontSize: 12),
            ),
        ],
      ),
    );
  }
}