import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:math';

class GrowthTrackingPage extends StatefulWidget {
  const GrowthTrackingPage({super.key});

  @override
  State<GrowthTrackingPage> createState() => _GrowthTrackingPageState();
}

class _GrowthTrackingPageState extends State<GrowthTrackingPage> {
  List<Map<String, dynamic>> heightData = [];
  List<Map<String, dynamic>> leafData = [];
  List<Map<String, dynamic>> healthData = [];

  void _addData(List<Map<String, dynamic>> list, String date, double value) {
    setState(() {
      list.add({"date": date, "value": value});
    });
  }

  void _showAddDataForm(String title, List<Map<String, dynamic>> targetList) {
    final controller = TextEditingController();
    DateTime? selectedDate;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              title: Text("Thêm dữ liệu $title",
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: () async {
                      final pickedDate = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2030),
                      );
                      if (pickedDate != null) {
                        setStateDialog(() {
                          selectedDate = pickedDate;
                        });
                      }
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: "Ngày",
                        border: OutlineInputBorder(),
                      ),
                      child: Text(
                        selectedDate == null
                            ? "Chọn ngày"
                            : "${selectedDate!.day}/${selectedDate!.month}",
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: controller,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Giá trị (%)",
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
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: () {
                    if (selectedDate != null && controller.text.isNotEmpty) {
                      _addData(
                        targetList,
                        "${selectedDate!.day}/${selectedDate!.month}",
                        double.parse(controller.text),
                      );
                      Navigator.pop(context);
                    }
                  },
                  child: const Text("Thêm"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  List<double> _calculateGrowth(List<Map<String, dynamic>> data) {
    if (data.length < 2) return [0];
    List<double> percentages = [0];
    for (int i = 1; i < data.length; i++) {
      double prev = data[i - 1]["value"];
      double current = data[i]["value"];
      double percent = ((current - prev) / prev) * 100;
      percentages.add(percent);
    }
    return percentages;
  }

  Widget _buildChart(String title, Color mainColor, Color bgColor,
      List<Map<String, dynamic>> dataList, VoidCallback onAdd) {
    final percentages = _calculateGrowth(dataList);

    return Card(
      color: bgColor,
      elevation: 4,
      shadowColor: mainColor.withOpacity(0.2),
      margin: const EdgeInsets.symmetric(vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: mainColor),
                ),
                IconButton(
                  icon: Icon(Icons.add_circle, color: mainColor, size: 28),
                  onPressed: onAdd,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Nếu chưa có dữ liệu
            if (dataList.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Column(
                  children: const [
                    Icon(Icons.insights, color: Colors.grey, size: 40),
                    SizedBox(height: 10),
                    Text(
                      "Chưa có dữ liệu.\nNhấn dấu + để thêm thông tin mới.",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              )
            else
              SizedBox(
                height: 220,
                child: LineChart(
                  LineChartData(
                    minY: 0,
                    maxY: 100,
                    gridData: FlGridData(
                        show: true,
                        getDrawingHorizontalLine: (value) => FlLine(
                            color: Colors.grey.shade300, strokeWidth: 0.8),
                        getDrawingVerticalLine: (value) => FlLine(
                            color: Colors.grey.shade300, strokeWidth: 0.8)),
                    titlesData: FlTitlesData(
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 40,
                          interval: 20,
                          getTitlesWidget: (value, meta) =>
                              Text("${value.toInt()}%"),
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            int index = value.toInt();
                            if (index >= 0 && index < dataList.length) {
                              return Text(
                                dataList[index]["date"],
                                style: const TextStyle(fontSize: 10),
                              );
                            }
                            return const Text('');
                          },
                        ),
                      ),
                      topTitles:
                          AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles:
                          AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    borderData: FlBorderData(
                      show: true,
                      border: Border.all(color: mainColor.withOpacity(0.3)),
                    ),
                    lineBarsData: [
                      LineChartBarData(
                        spots: List.generate(
                          percentages.length,
                          (index) => FlSpot(
                              index.toDouble(),
                              min(100, max(0, percentages[index]))),
                        ),
                        isCurved: true,
                        gradient: LinearGradient(colors: [
                          mainColor,
                          mainColor.withOpacity(0.7)
                        ]),
                        barWidth: 3,
                        dotData: FlDotData(show: true),
                        belowBarData: BarAreaData(
                          show: true,
                          gradient: LinearGradient(
                            colors: [
                              mainColor.withOpacity(0.3),
                              mainColor.withOpacity(0.05)
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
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
          "Theo dõi sinh trưởng cây cà phê",
          style: TextStyle(color: Colors.black87),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFFE8F5E9),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildChart(
              "🍃 Chiều cao cây (%)",
              const Color(0xFF43A047), 
              const Color(0xFFE8F5E9), 
              heightData,
              () => _showAddDataForm("Chiều cao cây", heightData),
            ),
            _buildChart(
              "🌿 Số lá (%)",
              const Color(0xFFE53935), 
              const Color(0xFFFFEBEE), 
              leafData,
              () => _showAddDataForm("Số lá", leafData),
            ),
            _buildChart(
              "🍀 Cây khỏe (%)",
              const Color(0xFF29B6F6), 
              const Color(0xFFE3F2FD), 
              healthData,
              () => _showAddDataForm("Cây khỏe", healthData),
            ),
          ],
        ),
      ),
    );
  }
}
