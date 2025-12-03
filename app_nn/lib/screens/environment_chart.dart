import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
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
  late List<DateTime> timestamps;

  final List<Color> npkColors = [Colors.red, Colors.green, Colors.blue]; // N, P, K

  @override
  void initState() {
    super.initState();
    data = widget.initialData
        .map((list) => list.map((e) => e.toDouble()).toList())
        .toList();

    timestamps = _generateTimestamps(data.isNotEmpty ? data[0].length : 0);
  }

  List<DateTime> _generateTimestamps(int points) {
    List<DateTime> times = [];
    DateTime now = DateTime.now();
    for (int i = 0; i < points; i++) {
      times.add(now.subtract(Duration(hours: points - i)));
    }
    return times;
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
      case 'Độ ẩm':
      case 'NPK':
        return 0;
      case 'pH đất':
        return 0;
      default:
        return 0;
    }
  }

  double _getMaxY() {
    switch (widget.label) {
      case 'Nhiệt độ':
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
      case 'Độ ẩm':
      case 'NPK':
        return 20;
      case 'pH đất':
        return 2;
      default:
        return 10;
    }
  }

  @override
  Widget build(BuildContext context) {
    double currentN = _safeValue(0, data.isNotEmpty ? data[0].length - 1 : 0);
    double currentP = data.length > 1 ? _safeValue(1, data[1].length - 1) : 0;
    double currentK = data.length > 2 ? _safeValue(2, data[2].length - 1) : 0;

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
            height: 160,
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
                      getTitlesWidget: (value, meta) =>
                          Text(value.toInt().toString(), style: const TextStyle(fontSize: 9)),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: (timestamps.length / 5).ceilToDouble(),
                      getTitlesWidget: (value, meta) {
                        int index = value.toInt();
                        if (index >= 0 && index < timestamps.length) {
                          return Text(
                            DateFormat('dd/MM').format(timestamps[index]),
                            style: const TextStyle(fontSize: 7),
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
                  Color lineColor = widget.label == 'NPK'
                      ? npkColors[i % npkColors.length]
                      : widget.color;

                  return LineChartBarData(
                    spots: data[i]
                        .asMap()
                        .entries
                        .map((e) => FlSpot(e.key.toDouble(), e.value))
                        .toList(),
                    isCurved: true,
                    color: lineColor,
                    barWidth: 1.5,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                        radius: 2,
                        color: widget.label == 'NPK'
                            ? npkColors[i % npkColors.length]
                            : widget.color,
                        strokeWidth: 0.5,
                        strokeColor: Colors.black.withOpacity(0.3),
                      ),
                    ),
                  );
                }),
                lineTouchData: LineTouchData(
                  enabled: true,
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (_) => Colors.black.withOpacity(0.7),
                    tooltipPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    fitInsideHorizontally: true,
                    fitInsideVertically: true,
                    tooltipMargin: 10,
                    getTooltipItems: (List<LineBarSpot> touchedSpots) {
                      return touchedSpots.map((spot) {
                        final index = spot.x.toInt();
                        final time = index < timestamps.length
                            ? DateFormat('dd/MM\nHH:mm').format(timestamps[index])
                            : '';
                        final value = spot.y.toStringAsFixed(2);
                        final label = widget.label == 'NPK'
                            ? (spot.barIndex == 0
                                ? 'N'
                                : spot.barIndex == 1
                                    ? 'P'
                                    : 'K')
                            : widget.label;
                        return LineTooltipItem(
                          '$label: $value ${widget.unit}\n$time',
                          const TextStyle(color: Colors.white, fontSize: 10),
                          textAlign: TextAlign.center,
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
              "Hiện tại: ${_safeValue(0, data.isNotEmpty ? data[0].length - 1 : 0).toStringAsFixed(2)} ${widget.unit}",
              style: const TextStyle(fontSize: 12),
            ),
        ],
      ),
    );
  }
}
