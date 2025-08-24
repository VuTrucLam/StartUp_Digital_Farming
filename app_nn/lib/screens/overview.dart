import 'package:flutter/material.dart';
import '../screens/environment_chart.dart';

class OverviewScreen extends StatefulWidget {
  const OverviewScreen({super.key});

  @override
  State<OverviewScreen> createState() => _OverviewScreenState();
}

class _OverviewScreenState extends State<OverviewScreen> {
  String? savedDate;
  String? savedQuantity;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ========================== Plant Health Status Card ==========================
            Container(
              padding: EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.green[50],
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Tình Trạng Vườn',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.green[900],
                        ),
                      ),
                      Icon(Icons.local_florist, color: Colors.green, size: 24),
                    ],
                  ),
                  SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Column(
                        children: [
                          Text(
                            '450',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text('Tổng số cây'),
                        ],
                      ),
                      Column(
                        children: [
                          Text(
                            '84.4%',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text('Tỷ lệ sống'),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Cập nhật: 16:48-47',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),

            SizedBox(height: 16),

            // ========================== Plant Status Distribution Section ==========================
            Container(
              padding: EdgeInsets.all(16.0),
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.bar_chart, color: Colors.blue, size: 24),
                      SizedBox(width: 8),
                      Text(
                        'Phân Bố Tình Trạng Cây',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  _buildStatusBar('Khỏe mạnh', 380, 84.4, Colors.green),
                  SizedBox(height: 8),
                  _buildStatusBar('Cần chú ý', 50, 11.1, Colors.yellow),
                  SizedBox(height: 8),
                  _buildStatusBar('Nguy hiểm', 20, 4.4, Colors.red),
                ],
              ),
            ),

            SizedBox(height: 16),

            // ========================== Environment Info Section ==========================
            Container(
              padding: EdgeInsets.all(16.0),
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Thông Số Môi Trường',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.purple[700],
                        ),
                      ),
                      Icon(Icons.check_circle, color: Colors.green, size: 20),
                    ],
                  ),
                  SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: EnvironmentChart(
                          icon: Icons.thermostat,
                          label: "Nhiệt độ",
                          range: "24-28°C",
                          initialData: [[25, 25.1, 25.2, 25.5, 25.7]],
                          color: Colors.red,
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: EnvironmentChart(
                          icon: Icons.water_drop,
                          label: "Độ ẩm",
                          range: "70-80%",
                          initialData: [[70, 72, 74, 76, 75, 77]],
                          color: Colors.blue,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: EnvironmentChart(
                          icon: Icons.bolt,
                          label: "pH đất",
                          range: "6.0-6.5",
                          initialData: [[6.1, 6.2, 6.3, 6.25, 6.3, 6.35]],
                          color: Colors.green,
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: EnvironmentChart(
                          icon: Icons.local_florist,
                          label: "NPK",
                          range:
                              "50-80 mg/kg (N), 20-40 mg/kg (P), 50-80 mg/kg (K)",
                          initialData: [
                            [42, 44, 46, 45, 47, 48], // N
                            [15, 18, 20, 22, 19, 21], // P
                            [40, 42, 44, 43, 45, 46], // K
                          ],
                          color: Colors.orange,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            SizedBox(height: 16),

            // ========================== Forecast & Advice Section ==========================
            Container(
              padding: EdgeInsets.all(16.0),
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.trending_up, color: Colors.orange, size: 24),
                      SizedBox(width: 8),
                      Text(
                        'Dự Đoán & Khuyên Nghị',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  _buildAdviceCard(
                    'Ngày hái tiếp theo',
                    '15/12/2025',
                    'Độ ẩm đất phù hợp',
                    color: Colors.blue[50],
                  ),
                  SizedBox(height: 16),
                  _buildAdviceCard(
                    'Dự đoán tăng trưởng',
                    'Tốc độ tăng trưởng: +15% so với tháng trước',
                    'Số cây ổn định',
                    color: Colors.green[100],
                  ),
                  SizedBox(height: 16),
                  _buildAdviceCard(
                    'Cảnh báo thời tiết',
                    'Dự báo mưa lớn trong 3 ngày tới',
                    'Cân nhắc thoát nước',
                    color: Colors.yellow[100],
                  ),
                ],
              ),
            ),

            SizedBox(height: 16),

            // ========================== Custom Output Section ==========================
            Container(
              padding: EdgeInsets.all(16.0),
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
              child: Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.note_alt, color: Colors.green, size: 24),
                          SizedBox(width: 8),
                          Text(
                            'Xuất lô',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.green[700],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16),
                      if (savedDate != null && savedQuantity != null) ...[
                        Text("Ngày: $savedDate", style: TextStyle(fontSize: 14)),
                        SizedBox(height: 4),
                        Text("Số lượng: $savedQuantity",
                            style: TextStyle(fontSize: 14)),
                        SizedBox(height: 16),
                        _buildStatusBar("Xuất lô", 80, 80, Colors.teal),
                      ] else
                        Text("Chưa có dữ liệu",
                            style: TextStyle(color: Colors.grey)),
                    ],
                  ),

                  // Nút tròn
                  Positioned(
                    top: 0,
                    right: 0,
                    child: FloatingActionButton(
                      backgroundColor: Colors.green,
                      mini: true,
                      onPressed: () => _showInputDialog(context),
                      child: Icon(Icons.add, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ========================== Helper Widgets ==========================
  Widget _buildStatusBar(
    String label,
    int value,
    double percentage,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(fontSize: 14, color: color)),
            Text(
              '$value (${percentage.toStringAsFixed(1)}%)',
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
        SizedBox(height: 4),
        LinearProgressIndicator(
          value: percentage / 100,
          backgroundColor: Colors.grey[300],
          color: color,
          minHeight: 10,
        ),
      ],
    );
  }

  Widget _buildAdviceCard(
    String title,
    String detail,
    String note, {
    Color? color,
  }) {
    return Container(
      padding: EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(detail, style: TextStyle(fontSize: 14)),
          SizedBox(height: 4),
          Text(note, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
        ],
      ),
    );
  }

  void _showInputDialog(BuildContext context) {
    final TextEditingController dateController = TextEditingController();
    final TextEditingController quantityController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Nhập dữ liệu"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: dateController,
                decoration: InputDecoration(labelText: "Ngày"),
              ),
              TextField(
                controller: quantityController,
                decoration: InputDecoration(labelText: "Số lượng"),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                setState(() {
                  savedDate = dateController.text;
                  savedQuantity = quantityController.text;
                });
                Navigator.pop(context);
              },
              child: Text("Xuất"),
            ),
          ],
        );
      },
    );
  }
}
