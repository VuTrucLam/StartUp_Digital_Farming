import 'package:flutter/material.dart';

class OverviewScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Plant Health Status Card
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
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                          ),
                          Text('Tổng số cây'),
                        ],
                      ),
                      Column(
                        children: [
                          Text(
                            '84.4%',
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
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
            // Plant Status Distribution Section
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
                  _buildStatusBar(
                    'Khỏe mạnh',
                    380,
                    84.4,
                    Colors.green,
                  ),
                  SizedBox(height: 8),
                  _buildStatusBar(
                    'Cân chu y',
                    50,
                    11.1,
                    Colors.yellow,
                  ),
                  SizedBox(height: 8),
                  _buildStatusBar(
                    'Nguy hiểm',
                    20,
                    4.4,
                    Colors.red,
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),
            // Environment Info Section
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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: _buildEnvCard('25°C', '+0.5°', Icons.thermostat, 'Nhiệt độ', '24-28°C')),
                      SizedBox(width: 8),
                      Expanded(child: _buildEnvCard('75%', '+2%', Icons.water_drop, 'Độ ẩm', '70-80%')),
                    ],
                  ),
                  SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: _buildEnvCard('6.3', '+0.1', Icons.bolt, 'pH đất', '6.0-6.5')),
                      SizedBox(width: 8),
                      Expanded(child: _buildEnvCard('45%', '+5%', Icons.wb_sunny, 'Ánh sáng', '40-60%')),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),
            // Forecast & Advice Section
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
                  SizedBox(
                    width: double.infinity,
                    child: _buildAdviceCard(
                      'Ngày hái tiếp theo',
                      '15/12/2025',
                      'Đã kiếm được thông tin tốt, độ ẩm đất phù hợp',
                      color: Colors.blue[50],
                    ),
                  ),
                  SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: _buildAdviceCard(
                      'Dự đoán tăng trưởng',
                      'Tốc độ tăng trưởng: +15% so với tháng trước',
                      'Điền thêm số cây, thời tiết ổn định',
                      color: Colors.green[100],
                    ),
                  ),
                  SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: _buildAdviceCard(
                      'Cảnh báo thời tiết',
                      'Dự báo mưa lớn trong 3 ngày tới',
                      'Cân nhắc bơm nước, giâm đất',
                      color: Colors.yellow[100],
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

  Widget _buildStatusBar(String label, int value, double percentage, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(fontSize: 14, color: color)),
            Text('$value (${percentage.toStringAsFixed(1)}%)',
                style: TextStyle(fontSize: 14)),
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

  Widget _buildEnvCard(String value, String change, IconData icon, String label, String range) {
    return Container(
      padding: EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: Colors.grey[600]),
              SizedBox(width: 4),
              Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text(change, style: TextStyle(fontSize: 12, color: Colors.green)),
            ],
          ),
          SizedBox(height: 4),
          Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600]), textAlign: TextAlign.center),
          Text(range, style: TextStyle(fontSize: 10, color: Colors.grey[500]), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildAdviceCard(String title, String detail, String note, {Color? color}) {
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
}