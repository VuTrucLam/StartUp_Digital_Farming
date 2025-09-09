import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shimmer/shimmer.dart'; 
import 'package:flutter/foundation.dart';
import '../screens/environment_chart.dart';
import 'forecast_advice_calendar.dart';

class OverviewScreen extends StatefulWidget {
  final String plotId;
  const OverviewScreen({super.key, required this.plotId});

  @override
  State<OverviewScreen> createState() => _OverviewScreenState();
}

class _OverviewScreenState extends State<OverviewScreen> {
  Map<String, dynamic>? plotData;
  bool isLoading = false;
  String? errorMessage;
  String? savedDate;
  String? savedQuantity;

  @override
  void initState() {
    super.initState();
    if (widget.plotId.isNotEmpty) {
      _fetchPlotDetails();
    }
  }
  String _getHost() {
    if (kIsWeb) return 'localhost';
    return '10.0.2.2';
  }

  Future<void> _fetchPlotDetails() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    try {
      final response = await http.get(Uri.parse('http://${_getHost()}:5000/plot/${widget.plotId}'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          plotData = data['plot'];
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = 'Không tìm thấy dữ liệu lô';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Lỗi kết nối: $e';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _fetchPlotDetails,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ========================== Plant Health Status Card ==========================
              Card(
                elevation: 6,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                child: Container(
                  padding: EdgeInsets.all(20.0),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.green[100]!, Colors.white],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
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
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.green[900],
                            ),
                          ),
                          Icon(Icons.local_florist, color: Colors.green[700], size: 30, semanticLabel: 'Tình trạng vườn'),
                        ],
                      ),
                      SizedBox(height: 20),
                      if (widget.plotId.isEmpty)
                        _buildEmptyState()
                      else if (isLoading)
                        _buildLoadingShimmer()
                      else if (errorMessage != null)
                        _buildErrorState()
                      else
                        _buildPlotDetails(),
                    ],
                  ),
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
                            initialData: [
                              [25, 25.1, 25.2, 25.5, 25.7],
                            ],
                            color: Colors.red,
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: EnvironmentChart(
                            icon: Icons.water_drop,
                            label: "Độ ẩm",
                            range: "70-80%",
                            initialData: [
                              [70, 72, 74, 76, 75, 77],
                            ],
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
                            initialData: [
                              [6.1, 6.2, 6.3, 6.25, 6.3, 6.35],
                            ],
                            color: Colors.green,
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: EnvironmentChart(
                            icon: Icons.local_florist,
                            label: "NPK",
                            range: "50-80 mg/kg (N), 20-40 mg/kg (P), 50-80 mg/kg (K)",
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

              // Forecast & Advice Section
              ForecastAdviceCalendar(plotId: widget.plotId),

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
                          Text("Số lượng: $savedQuantity", style: TextStyle(fontSize: 14)),
                          SizedBox(height: 16),
                          _buildStatusBar("Xuất lô", 80, 80, Colors.teal),
                        ] else
                          Text("Chưa có dữ liệu", style: TextStyle(color: Colors.grey)),
                      ],
                    ),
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

  Widget _buildEmptyState() {
    return Row(
      children: [
        Icon(Icons.info_outline, color: Colors.grey[600], size: 24, semanticLabel: 'Thông báo'),
        SizedBox(width: 12),
        Expanded(
          child: Text(
            'Vui lòng chọn lô từ trang Quản lý Lô',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(width: 200, height: 18, color: Colors.white),
          SizedBox(height: 12),
          Container(width: double.infinity, height: 18, color: Colors.white),
          SizedBox(height: 12),
          Container(width: 150, height: 18, color: Colors.white),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.error_outline, color: Colors.red[600], size: 24, semanticLabel: 'Lỗi'),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                errorMessage!,
                style: TextStyle(fontSize: 16, color: Colors.red[600]),
              ),
            ),
          ],
        ),
        SizedBox(height: 12),
        Align(
          alignment: Alignment.center,
          child: ElevatedButton.icon(
            onPressed: _fetchPlotDetails,
            icon: Icon(Icons.refresh, size: 18),
            label: Text('Thử lại'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green[700],
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPlotDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInfoRow(
          icon: Icons.calendar_today,
          label: 'Ngày vào',
          value: plotData!['date_planted'] ?? 'N/A',
          color: Colors.blue[700]!,
        ),
        SizedBox(height: 16),
        _buildInfoRow(
          icon: Icons.event_available,
          label: 'Ngày xuất dự kiến',
          value: plotData!['expected_harvest'] ?? 'N/A',
          color: Colors.blue[700]!,
        ),
        SizedBox(height: 16),
        _buildInfoRow(
          icon: Icons.label,
          label: 'Tên lô',
          value: plotData!['name'] ?? 'N/A',
          color: Colors.green[700]!,
        ),
        SizedBox(height: 16),
        _buildInfoRow(
          icon: Icons.info,
          label: 'Trạng thái',
          value: plotData!['status'] ?? 'N/A',
          color:Colors.white,
        ),
        SizedBox(height: 16),
        _buildInfoRow(
          icon: Icons.account_tree,
          label: 'Số lượng',
          value: plotData!['tree_count']?.toString() ?? 'N/A',
          color: Colors.orange[700]!,
        ),
        SizedBox(height: 16),
        _buildInfoRow(
          icon: Icons.local_florist,
          label: 'Giống',
          value: plotData!['variety'] ?? 'N/A',
          color: Colors.purple[700]!,
        ),
        SizedBox(height: 12),
        
      ],
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    bool isStatus = false,
  }) {
    return Row(
      children: [
        Icon(icon, color: color, size: 22, semanticLabel: label),
        SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: Text(
            '$label: ',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
          ),
        ),
        Expanded(
          flex: 3,
          child: isStatus
              ? Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    value,
                    style: TextStyle(fontSize: 16, color: color, fontWeight: FontWeight.w600),
                    textAlign: TextAlign.right,
                  ),
                )
              : Text(
                  value,
                  style: TextStyle(fontSize: 16, color: Colors.black87),
                  textAlign: TextAlign.right,
                ),
        ),
      ],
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