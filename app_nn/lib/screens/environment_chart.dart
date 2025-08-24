import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:async';
import 'dart:math' as math;

class EnvironmentChart extends StatefulWidget {
  final IconData icon;
  final String label;
  final String range;
  final List<List<double>> initialData; // 1-3 line
  final Color color;

  const EnvironmentChart({
    super.key,
    required this.icon,
    required this.label,
    required this.range,
    required this.initialData,
    this.color = Colors.blue,
  });

  @override
  State<EnvironmentChart> createState() => _EnvironmentChartState();
}

class _EnvironmentChartState extends State<EnvironmentChart> {
  late List<List<double>> data;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    // Ép kiểu double và giữ đúng số line
    data = widget.initialData.map((list) => list.map((e) => e.toDouble()).toList()).toList();

    // Cập nhật dữ liệu tự động
    _timer = Timer.periodic(Duration(minutes: 1), (_) => _updateRandomData());
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _updateRandomData() {
    setState(() {
      for (int i = 0; i < data.length; i++) {
        double newValue;
        if (widget.label == 'NPK') {
          // NPK: N, P, K với phạm vi riêng
          if (i == 0) newValue = 20 + math.Random().nextDouble() * 80;  // N
          else if (i == 1) newValue = 10 + math.Random().nextDouble() * 40; // P
          else newValue = 20 + math.Random().nextDouble() * 80; // K
        } else if (widget.label == 'Nhiệt độ') {
          newValue = 24 + math.Random().nextDouble() * 4; // 24-28
        } else if (widget.label == 'Độ ẩm') {
          newValue = 70 + math.Random().nextDouble() * 10; // 70-80
        } else if (widget.label == 'pH đất') {
          newValue = 6.0 + math.Random().nextDouble() * 0.5; // 6.0-6.5
        } else {
          newValue = math.Random().nextDouble() * 100; // chart khác
        }

        data[i].add(newValue);
        if (data[i].length > 20) data[i].removeAt(0); // giữ 20 điểm gần nhất
      }
    });
  }

  // Giá trị an toàn
  double _safeValue(int lineIndex, int spotIndex) {
    if (lineIndex < data.length && spotIndex < data[lineIndex].length) return data[lineIndex][spotIndex];
    return 0;
  }

  // Suggestion dựa trên label
  String getDynamicSuggestion(double n, double p, double k) {
    switch (widget.label) {
      case 'NPK':
        bool nIdeal = n >= 50 && n <= 80;
        bool pIdeal = p >= 20 && p <= 40;
        bool kIdeal = k >= 50 && k <= 80;
        if (nIdeal && pIdeal && kIdeal) return 'NPK lý tưởng';
        String suggestion = 'Cảnh báo: ';
        if (!nIdeal) suggestion += 'N${n < 50 ? ' thấp' : ' cao'}, ';
        if (!pIdeal) suggestion += 'P${p < 20 ? ' thấp' : ' cao'}, ';
        if (!kIdeal) suggestion += 'K${k < 50 ? ' thấp' : ' cao'}';
        return suggestion.trim() + ', cần điều chỉnh phân bón';
      case 'Nhiệt độ':
        if (n < 24) return 'Nhiệt độ thấp';
        if (n > 28) return 'Nhiệt độ cao';
        return 'Nhiệt độ lý tưởng';
      case 'Độ ẩm':
        if (n < 70) return 'Độ ẩm thấp';
        if (n > 80) return 'Độ ẩm cao';
        return 'Độ ẩm lý tưởng';
      case 'pH đất':
        if (n < 6.0) return 'pH thấp';
        if (n > 6.5) return 'pH cao';
        return 'pH lý tưởng';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    // Giá trị hiện tại
    double currentN = _safeValue(0, data[0].length - 1);
    double currentP = data.length > 1 ? _safeValue(1, data[1].length - 1) : 0;
    double currentK = data.length > 2 ? _safeValue(2, data[2].length - 1) : 0;

    final colors = [Colors.red, Colors.green, Colors.blue];

    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: widget.color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 4, spreadRadius: 1)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Icon(widget.icon, color: widget.color),
              SizedBox(width: 8),
              Text(widget.label, style: TextStyle(fontWeight: FontWeight.bold, color: widget.color)),
            ],
          ),
          SizedBox(height: 8),

          // Line Chart
          SizedBox(
            height: 100,
            child: LineChart(
              LineChartData(
                titlesData: FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                gridData: FlGridData(show: false),
                lineBarsData: List.generate(data.length, (i) {
                  return LineChartBarData(
                    spots: data[i].asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value)).toList(),
                    isCurved: true,
                    color: data.length == 1 ? widget.color : colors[i % 3], // 1 line dùng widget.color, nhiều line dùng red/green/blue
                    barWidth: 2,
                    dotData: FlDotData(show: true),
                  );
                }),
                lineTouchData: LineTouchData(
                  handleBuiltInTouches: true,
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (touchedSpot) => Colors.white,
                    getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((touchedSpot) {
                        int lineIndex = touchedSpot.barIndex;
                        int spotIndex = touchedSpot.spotIndex;

                        double n = _safeValue(0, spotIndex);
                        double p = _safeValue(1, spotIndex);
                        double k = _safeValue(2, spotIndex);

                        String nutrient = lineIndex < 3 ? ['N', 'P', 'K'][lineIndex] : 'Value';
                        String suggestion = getDynamicSuggestion(n, p, k);

                        return LineTooltipItem(
                          '$nutrient: ${touchedSpot.y.toStringAsFixed(2)}\n$suggestion',
                          TextStyle(
                            color: data.length == 1 ? widget.color : colors[lineIndex % 3],
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        );
                      }).toList();
                    },
                    tooltipPadding: EdgeInsets.all(8),
                    tooltipMargin: 16,
                    fitInsideHorizontally: true,
                    fitInsideVertically: true,
                    maxContentWidth: 150,
                    rotateAngle: 0,
                  ),
                ),
              ),
            ),
          ),

          SizedBox(height: 4),
          Text(
            data.length == 1
                ? 'Hiện tại: ${widget.label} ${currentN.toStringAsFixed(2)} '
                : 'Hiện tại: N ${currentN.toStringAsFixed(2)}, P ${currentP.toStringAsFixed(2)}, K ${currentK.toStringAsFixed(2)}',
            style: TextStyle(fontSize: 14),
          ),
          Text(
            data.length == 1
                ? 'Gợi ý: ${getDynamicSuggestion(currentN, 0, 0)}'
                : 'Gợi ý: ${getDynamicSuggestion(currentN, currentP, currentK)}',
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}
