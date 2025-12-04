// lib/pages/growth_tracking_page.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

class GrowthTrackingPage extends StatefulWidget {
  final String plotId;
  const GrowthTrackingPage({super.key, required this.plotId});

  @override
  State<GrowthTrackingPage> createState() => _GrowthTrackingPageState();
}

class _GrowthTrackingPageState extends State<GrowthTrackingPage> {
  // Dữ liệu % tăng trưởng
  List<Map<String, dynamic>> heightData = [];
  List<Map<String, dynamic>> leafData = [];
  List<Map<String, dynamic>> healthData = [];

  // Giá trị thực tế để hiện trong tooltip
  List<num> heightRawValues = [];
  List<num> leafRawValues = [];
  List<num> healthRawValues = [];

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAllGrowthData();
  }

  String _getHost() => kIsWeb ? 'localhost' : '10.0.2.2';

  Future<void> _loadAllGrowthData() async {
    setState(() => _isLoading = true);
    await Future.wait([
      _loadHeightGrowth(),
      _loadLeafGrowth(),
      _loadHealthGrowth(),
    ]);
    setState(() => _isLoading = false);
  }

  // =================== CHIỀU CAO ===================
  Future<void> _loadHeightGrowth() async {
    try {
      final res = await http.get(
        Uri.parse(
          "http://${_getHost()}:5000/growth/height-rate/${widget.plotId}",
        ),
      );
      if (res.statusCode == 200) {
        final List logs = jsonDecode(res.body)['growth_height_rate'] ?? [];
        setState(() {
          heightData = logs
              .map(
                (e) => {
                  "date": e['date'],
                  "value": (e['growth_rate'] ?? 0).toDouble(),
                },
              )
              .toList();
          heightRawValues = logs.map<num>((e) => e['height'] ?? 0).toList();
        });
      }
    } catch (e) {
      print(e);
    }
  }

  Future<void> _addHeightLog(String date, double height) async {
    await http.post(
      Uri.parse("http://${_getHost()}:5000/growth/height"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "plot_id": widget.plotId,
        "date": date,
        "height": height,
      }),
    );
    _loadHeightGrowth();
  }

  // =================== SỐ CẶP LÁ ===================
  Future<void> _loadLeafGrowth() async {
    try {
      final res = await http.get(
        Uri.parse(
          "http://${_getHost()}:5000/growth/leaf-rate/${widget.plotId}",
        ),
      );
      if (res.statusCode == 200) {
        final List logs = jsonDecode(res.body)['growth_leaf_rate'] ?? [];
        setState(() {
          leafData = logs
              .map(
                (e) => {
                  "date": e['date'],
                  "value": (e['growth_rate'] ?? 0).toDouble(),
                },
              )
              .toList();
          leafRawValues = logs.map<num>((e) => e['leaf_pairs'] ?? 0).toList();
        });
      }
    } catch (e) {
      print(e);
    }
  }

  Future<void> _addLeafLog(String date, int leafPairs) async {
    await http.post(
      Uri.parse("http://${_getHost()}:5000/growth/leaf"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "plot_id": widget.plotId,
        "date": date,
        "leaf_pairs": leafPairs,
      }),
    );
    _loadLeafGrowth();
  }

  // =================== CÂY KHỎE ===================
  Future<void> _loadHealthGrowth() async {
    try {
      final res = await http.get(
        Uri.parse(
          "http://${_getHost()}:5000/growth/health-rate/${widget.plotId}",
        ),
      );
      if (res.statusCode == 200) {
        final List logs = jsonDecode(res.body)['growth_health_rate'] ?? [];
        setState(() {
          healthData = logs
              .map(
                (e) => {
                  "date": e['date'],
                  "value": (e['growth_rate'] ?? 0).toDouble(),
                },
              )
              .toList();
          healthRawValues = logs
              .map<num>((e) => e['healthy_trees'] ?? 0)
              .toList();
        });
      }
    } catch (e) {
      print(e);
    }
  }

  Future<void> _addHealthLog(String date, int healthyTrees) async {
    await http.post(
      Uri.parse("http://${_getHost()}:5000/growth/health"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "plot_id": widget.plotId,
        "date": date,
        "healthy_trees": healthyTrees,
      }),
    );
    _loadHealthGrowth();
  }

  void _showAddDataForm({
    required String title,
    required Color color,
    required Future<void> Function(String date, num value) onSave,
    String unit = "cm",
  }) {
    final controller = TextEditingController();
    DateTime selectedDate = DateTime.now();

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Text(
              "Thêm $title",
              style: TextStyle(color: color, fontWeight: FontWeight.bold),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null)
                      setStateDialog(() => selectedDate = picked);
                  },
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: "Ngày",
                      border: OutlineInputBorder(),
                      suffixIcon: Icon(Icons.calendar_today, color: color),
                    ),
                    child: Text(
                      "${selectedDate.day.toString().padLeft(2, '0')}/${selectedDate.month.toString().padLeft(2, '0')}/${selectedDate.year}",
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: controller,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: title.contains("cao")
                        ? "Chiều cao ($unit)"
                        : title.contains("lá")
                        ? "Số cặp lá"
                        : "Số cây khỏe",
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Hủy"),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: color),
                onPressed: () {
                  final val = num.tryParse(controller.text);
                  if (val == null || val <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Vui lòng nhập số hợp lệ > 0"),
                      ),
                    );
                    return;
                  }
                  final dateStr =
                      "${selectedDate.day.toString().padLeft(2, '0')}/${selectedDate.month.toString().padLeft(2, '0')}/${selectedDate.year}";
                  onSave(dateStr, val);
                  Navigator.pop(context);
                },
                child: const Text("Lưu", style: TextStyle(color: Colors.white)),
              ),
            ],
          );
        },
      ),
    );
  }

  // =================== CHART + TOOLTIP ===================
  Widget _buildChart(
    String title,
    Color mainColor,
    Color bgColor,
    List<Map<String, dynamic>> dataList,
    List<num> rawValues,
    String unit,
    VoidCallback onAdd,
  ) {
    Widget bottomTitleWidgets(double value, TitleMeta meta) {
      final int index = value.toInt();
      if (index < 0 || index >= dataList.length) return const SizedBox();
      return SideTitleWidget(
        axisSide: meta.axisSide,
        child: Text(
          dataList[index]["date"],
          style: const TextStyle(
            fontSize: 10.5,
            color: Colors.black54,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    return Card(
      color: bgColor,
      elevation: 6,
      margin: const EdgeInsets.symmetric(vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: mainColor,
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.add_circle, color: mainColor, size: 30),
                  onPressed: onAdd,
                ),
              ],
            ),
            const SizedBox(height: 20),
            dataList.isEmpty
                ? const SizedBox(
                    height: 240,
                    child: Center(
                      child: Text(
                        "Chưa có dữ liệu",
                        style: TextStyle(color: Colors.grey, fontSize: 15),
                      ),
                    ),
                  )
                : SizedBox(
                    height: 260,
                    child: LineChart(
                      LineChartData(
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          horizontalInterval: 20,
                          getDrawingHorizontalLine: (_) => FlLine(
                            color: Colors.grey.withOpacity(0.15),
                            strokeWidth: 1,
                          ),
                        ),
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 32,
                              interval: 1,
                              getTitlesWidget: bottomTitleWidgets,
                            ),
                          ),
                          leftTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        minX: 0,
                        maxX: dataList.length <= 1
                            ? 1
                            : (dataList.length - 1).toDouble(),
                        minY: -50,
                        maxY: 300,

                        lineTouchData: LineTouchData(
                          enabled: true,
                          touchTooltipData: LineTouchTooltipData(
                            getTooltipColor: (_) => Colors.black87,
                            tooltipRoundedRadius: 12,
                            tooltipPadding: const EdgeInsets.all(14),
                            getTooltipItems: (spots) => spots.map((spot) {
                              final i = spot.spotIndex;
                              final percent = spot.y;
                              final raw = i < rawValues.length
                                  ? rawValues[i]
                                  : 0;
                              return LineTooltipItem(
                                '${dataList[i]["date"]}\n${percent >= 0 ? '+' : ''}${percent.toStringAsFixed(1)}%\n$raw $unit',
                                const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              );
                            }).toList(),
                          ),
                        ),

                        lineBarsData: [
                          LineChartBarData(
                            spots: dataList
                                .asMap()
                                .entries
                                .map(
                                  (e) => FlSpot(
                                    e.key.toDouble(),
                                    e.value["value"],
                                  ),
                                )
                                .toList(),
                            isCurved: true,
                            curveSmoothness: 0.35,
                            color: mainColor,
                            barWidth: 4.5,
                            dotData: FlDotData(
                              show: true,
                              getDotPainter: (_, __, ___, ____) =>
                                  FlDotCirclePainter(
                                    radius: 6,
                                    color: Colors.white,
                                    strokeWidth: 3,
                                    strokeColor: mainColor,
                                  ),
                            ),
                            belowBarData: BarAreaData(
                              show: true,
                              color: mainColor.withOpacity(0.25),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F7),
      appBar: AppBar(
        title: const Text(
          "Theo dõi sinh trưởng",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFE8F5E9),
        foregroundColor: Colors.black87,
      ),
      body: RefreshIndicator(
        onRefresh: _loadAllGrowthData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildChart(
                "Chiều cao cây (%)",
                const Color(0xFF43A047),
                const Color(0xFFE8F5E9),
                heightData,
                heightRawValues,
                "cm",
                () => _showAddDataForm(
                  title: "Chiều cao cây",
                  color: const Color(0xFF43A047),
                  onSave: (date, value) =>
                      _addHeightLog(date, value.toDouble()),
                ),
              ),
              _buildChart(
                "Số cặp lá (%)",
                const Color(0xFFE53935),
                const Color(0xFFFFEBEE),
                leafData,
                leafRawValues,
                "cặp",
                () => _showAddDataForm(
                  title: "Số cặp lá",
                  color: const Color(0xFFE53935),
                  onSave: (date, value) => _addLeafLog(date, value.toInt()),
                ),
              ),
              _buildChart(
                "Tỷ lệ cây khỏe (%)",
                const Color(0xFF29B6F6),
                const Color(0xFFE3F2FD),
                healthData,
                healthRawValues,
                "cây",
                () => _showAddDataForm(
                  title: "Số cây khỏe",
                  color: const Color(0xFF29B6F6),
                  onSave: (date, value) => _addHealthLog(date, value.toInt()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
