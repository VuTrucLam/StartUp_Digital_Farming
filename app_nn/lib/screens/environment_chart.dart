import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class EnvironmentChart extends StatefulWidget {
  final IconData icon;
  final String label;
  final String range;
  final List<double> initialData;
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
  late List<double> data;

  @override
  void initState() {
    super.initState();
    data = List.from(widget.initialData);
  }

  /// Gọi hàm này để cập nhật dữ liệu mới từ sensor
  void updateData(double newValue) {
    setState(() {
      data.add(newValue);
      if (data.length > 20) data.removeAt(0); // giữ 20 điểm gần nhất
    });
  }

  String getDynamicSuggestion(double value) {
    if (widget.label == 'Nhiệt độ') {
      if (value >= 24 && value <= 28) return 'Nhiệt độ lý tưởng';
      if (value > 28) return 'Cảnh báo! Nhiệt độ quá cao';
      return 'Nhiệt độ thấp, cần làm ấm';
    } else if (widget.label == 'Độ ẩm') {
      if (value >= 70 && value <= 80) return 'Độ ẩm vừa đủ';
      if (value > 80) return 'Cảnh báo! Độ ẩm quá cao';
      return 'Độ ẩm thấp, cần tưới nước';
    } else if (widget.label == 'pH đất') {
      if (value >= 6.0 && value <= 6.5) return 'pH đất lý tưởng';
      if (value > 6.5) return 'Cảnh báo! pH đất quá cao';
      return 'pH đất thấp, cần điều chỉnh';
    } else if (widget.label == 'Ánh sáng') {
      if (value >= 40 && value <= 60) return 'Ánh sáng vừa đủ';
      if (value > 60) return 'Cảnh báo! Ánh sáng quá mạnh';
      return 'Ánh sáng yếu, cần bổ sung';
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    double currentValue = data.isNotEmpty ? data.last : 0;

    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: widget.color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: icon + label
          Row(
            children: [
              Icon(widget.icon, color: widget.color),
              SizedBox(width: 8),
              Text(
                widget.label,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: widget.color,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),

          // Line chart
          SizedBox(
            height: 100,
            child: LineChart(
              LineChartData(
                titlesData: FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                gridData: FlGridData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: data.asMap().entries
                        .map((e) => FlSpot(e.key.toDouble(), e.value))
                        .toList(),
                    isCurved: true,
                    color: widget.color,
                    barWidth: 3,
                    dotData: FlDotData(show: true),
                  ),
                ],
                lineTouchData: LineTouchData(
                  handleBuiltInTouches: true,
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (touchedSpot) => Colors.white,
                    getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((touchedSpot) {
                        String suggestion = getDynamicSuggestion(touchedSpot.y);
                        return LineTooltipItem(
                          '${widget.label}: ${touchedSpot.y.toStringAsFixed(2)}\n${suggestion}',
                          TextStyle(
                            color: widget.color,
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

          // Current value + suggestion
          Text(
            'Hiện tại: ${currentValue.toStringAsFixed(2)}',
            style: TextStyle(fontSize: 14),
          ),
          Text(
            'Gợi ý: ${getDynamicSuggestion(currentValue)}',
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}