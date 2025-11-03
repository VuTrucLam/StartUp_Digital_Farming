import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shimmer/shimmer.dart';
import 'package:flutter/foundation.dart';
import '../screens/environment_chart.dart';
import 'forecast_advice_calendar.dart';
import 'package:intl/intl.dart';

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
  // 🔥 thêm biến để lưu danh sách xuất
  List<Map<String, dynamic>> exports = [];
  bool isExportLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.plotId.isNotEmpty) {
      _fetchPlotDetails();
      _fetchExports();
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
      final response = await http.get(
        Uri.parse('http://${_getHost()}:5000/plot/${widget.plotId}'),
      );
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

  // 🔥 Hàm gọi API lấy thông tin xuất của lô
  Future<void> _fetchExports() async {
    setState(() => isExportLoading = true);
    try {
      final response = await http.get(
        Uri.parse('http://${_getHost()}:5000/harvest_exports/${widget.plotId}'),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is List) {
          setState(() {
            exports = List<Map<String, dynamic>>.from(data);
          });
        }
      }
    } catch (e) {
      debugPrint("Lỗi khi tải export: $e");
    }
    setState(() => isExportLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          await _fetchPlotDetails();
          await _fetchExports();
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ========================== Plant Health Status Card ==========================
              Card(
                elevation: 6,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Container(
                  padding: const EdgeInsets.all(20.0),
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
                          Icon(
                            Icons.local_florist,
                            color: Colors.green[700],
                            size: 30,
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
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
              const SizedBox(height: 16),
              // ========================== Plant Status Distribution Section ==========================
              Container(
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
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
                    const SizedBox(height: 16),
                    _buildStatusBar('Khỏe mạnh', 380, 84.4, Colors.green),
                    const SizedBox(height: 8),
                    _buildStatusBar('Cần chú ý', 50, 11.1, Colors.yellow),
                    const SizedBox(height: 8),
                    _buildStatusBar('Nguy hiểm', 20, 4.4, Colors.red),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // ========================== Environment Info Section ==========================
              LayoutBuilder(
                builder: (context, constraints) {
                  bool isDesktop = constraints.maxWidth > 600;
                  if (isDesktop) {
                    return Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: EnvironmentChart(
                                icon: Icons.thermostat,
                                label: "Nhiệt độ",
                                unit: "°C",
                                initialData: [
                                  [
                                    24.5,
                                    24.8,
                                    25.0,
                                    25.2,
                                    25.5,
                                    25.7,
                                    25.3,
                                    24.9,
                                    25.1,
                                    25.4,
                                    25.6,
                                    25.8,
                                    25.2,
                                    24.7,
                                    24.9,
                                    25.3,
                                    25.5,
                                    25.7,
                                    25.4,
                                    25.0,
                                    24.8,
                                  ],
                                ],
                                color: Colors.red,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: EnvironmentChart(
                                icon: Icons.water_drop,
                                label: "Độ ẩm",
                                unit: "%",
                                initialData: [
                                  [
                                    70.0,
                                    71.5,
                                    72.0,
                                    72.5,
                                    73.0,
                                    74.0,
                                    73.5,
                                    72.8,
                                    71.9,
                                    72.3,
                                    73.1,
                                    74.2,
                                    73.7,
                                    72.5,
                                    71.8,
                                    72.4,
                                    73.2,
                                    74.1,
                                    73.6,
                                    72.9,
                                    71.7,
                                  ],
                                ],
                                color: Colors.blue,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: EnvironmentChart(
                                icon: Icons.bolt,
                                label: "pH đất",
                                unit: "",
                                initialData: [
                                  [
                                    6.0,
                                    6.1,
                                    6.2,
                                    6.1,
                                    6.3,
                                    6.2,
                                    6.1,
                                    6.0,
                                    6.2,
                                    6.3,
                                    6.1,
                                    6.2,
                                    6.0,
                                    6.1,
                                    6.2,
                                    6.3,
                                    6.1,
                                    6.2,
                                    6.0,
                                    6.1,
                                    6.2,
                                  ],
                                ],
                                color: Colors.green,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: EnvironmentChart(
                                icon: Icons.local_florist,
                                label: "NPK",
                                unit: "mg/kg",
                                initialData: [
                                  [
                                    40.0,
                                    41.5,
                                    42.0,
                                    42.5,
                                    43.0,
                                    44.0,
                                    43.5,
                                    42.8,
                                    41.9,
                                    42.3,
                                    43.1,
                                    44.2,
                                    43.7,
                                    42.5,
                                    41.8,
                                    42.4,
                                    43.2,
                                    44.1,
                                    43.6,
                                    42.9,
                                    41.7,
                                  ],
                                  [
                                    15.0,
                                    15.5,
                                    16.0,
                                    16.5,
                                    17.0,
                                    17.5,
                                    17.2,
                                    16.8,
                                    16.3,
                                    16.7,
                                    17.1,
                                    17.4,
                                    17.0,
                                    16.6,
                                    16.2,
                                    16.8,
                                    17.2,
                                    17.5,
                                    17.1,
                                    16.7,
                                    16.4,
                                  ],
                                  [
                                    30.0,
                                    30.5,
                                    31.0,
                                    31.5,
                                    32.0,
                                    32.5,
                                    32.2,
                                    31.8,
                                    31.3,
                                    31.7,
                                    32.1,
                                    32.4,
                                    32.0,
                                    31.6,
                                    31.2,
                                    31.8,
                                    32.2,
                                    32.5,
                                    32.1,
                                    31.7,
                                    31.4,
                                  ],
                                ],
                                color: Colors.orange,
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  } else {
                    return Column(
                      children: [
                        EnvironmentChart(
                          icon: Icons.thermostat,
                          label: "Nhiệt độ",
                          unit: "°C",
                          initialData: [
                            [
                              24.5,
                              24.8,
                              25.0,
                              25.2,
                              25.5,
                              25.7,
                              25.3,
                              24.9,
                              25.1,
                              25.4,
                              25.6,
                              25.8,
                              25.2,
                              24.7,
                              24.9,
                              25.3,
                              25.5,
                              25.7,
                              25.4,
                              25.0,
                              24.8,
                            ],
                          ],
                          color: Colors.red,
                        ),
                        const SizedBox(height: 12),
                        EnvironmentChart(
                          icon: Icons.water_drop,
                          label: "Độ ẩm",
                          unit: "%",
                          initialData: [
                            [
                              70.0,
                              71.5,
                              72.0,
                              72.5,
                              73.0,
                              74.0,
                              73.5,
                              72.8,
                              71.9,
                              72.3,
                              73.1,
                              74.2,
                              73.7,
                              72.5,
                              71.8,
                              72.4,
                              73.2,
                              74.1,
                              73.6,
                              72.9,
                              71.7,
                            ],
                          ],
                          color: Colors.blue,
                        ),
                        const SizedBox(height: 12),
                        EnvironmentChart(
                          icon: Icons.bolt,
                          label: "pH đất",
                          unit: "",
                          initialData: [
                            [
                              6.0,
                              6.1,
                              6.2,
                              6.1,
                              6.3,
                              6.2,
                              6.1,
                              6.0,
                              6.2,
                              6.3,
                              6.1,
                              6.2,
                              6.0,
                              6.1,
                              6.2,
                              6.3,
                              6.1,
                              6.2,
                              6.0,
                              6.1,
                              6.2,
                            ],
                          ],
                          color: Colors.green,
                        ),
                        const SizedBox(height: 12),
                        EnvironmentChart(
                          icon: Icons.local_florist,
                          label: "NPK",
                          unit: "mg/kg",
                          initialData: [
                            [
                              40.0,
                              41.5,
                              42.0,
                              42.5,
                              43.0,
                              44.0,
                              43.5,
                              42.8,
                              41.9,
                              42.3,
                              43.1,
                              44.2,
                              43.7,
                              42.5,
                              41.8,
                              42.4,
                              43.2,
                              44.1,
                              43.6,
                              42.9,
                              41.7,
                            ],
                            [
                              15.0,
                              15.5,
                              16.0,
                              16.5,
                              17.0,
                              17.5,
                              17.2,
                              16.8,
                              16.3,
                              16.7,
                              17.1,
                              17.4,
                              17.0,
                              16.6,
                              16.2,
                              16.8,
                              17.2,
                              17.5,
                              17.1,
                              16.7,
                              16.4,
                            ],
                            [
                              30.0,
                              30.5,
                              31.0,
                              31.5,
                              32.0,
                              32.5,
                              32.2,
                              31.8,
                              31.3,
                              31.7,
                              32.1,
                              32.4,
                              32.0,
                              31.6,
                              31.2,
                              31.8,
                              32.2,
                              32.5,
                              32.1,
                              31.7,
                              31.4,
                            ],
                          ],
                          color: Colors.orange,
                        ),
                      ],
                    );
                  }
                },
              ),
              const SizedBox(height: 16),
              // Forecast & Advice Section
              ForecastAdviceCalendar(plotId: widget.plotId),
              // ========================== Xuất lô Section ==========================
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
                        if (isExportLoading)
                          const Center(child: CircularProgressIndicator())
                        else if (exports.isEmpty)
                          Text(
                            "Chưa có dữ liệu xuất",
                            style: TextStyle(color: Colors.grey),
                          )
                        else
                          Column(
                            children: exports.map((e) {
                              final ratioStr = e['yield_ratio']
                                  .toString()
                                  .replaceAll('%', '');
                              final ratio = double.tryParse(ratioStr) ?? 0;
                              return Card(
                                margin: const EdgeInsets.symmetric(vertical: 6),
                                child: ListTile(
                                  leading: Icon(
                                    Icons.local_shipping,
                                    color: Colors.teal,
                                  ),
                                  title: Text("Ngày: ${e['export_date']}"),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text("Số lượng: ${e['export_quantity']}"),
                                      const SizedBox(height: 4),
                                      Text("Tỷ lệ: ${e['yield_ratio']}"),
                                      const SizedBox(height: 4),
                                      LinearProgressIndicator(
                                        value: ratio / 100,
                                        minHeight: 8,
                                        backgroundColor: Colors.grey[300],
                                        color: Colors.green,
                                      ),
                                      const SizedBox(height: 4),
                                      Text("Đánh giá: ${e['evaluation']}"),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                      ],
                    ),
                    if (exports.isEmpty)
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
              style: const TextStyle(fontSize: 14),
            ),
          ],
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: percentage / 100,
          backgroundColor: Colors.grey[300],
          color: color,
          minHeight: 10,
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Row(
      children: [
        Icon(Icons.info_outline, color: Colors.grey[600], size: 24),
        const SizedBox(width: 12),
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
          const SizedBox(height: 12),
          Container(width: double.infinity, height: 18, color: Colors.white),
          const SizedBox(height: 12),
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
            Icon(Icons.error_outline, color: Colors.red[600], size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                errorMessage!,
                style: TextStyle(fontSize: 16, color: Colors.red[600]),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.center,
          child: ElevatedButton.icon(
            onPressed: _fetchPlotDetails,
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Thử lại'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green[700],
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
        const SizedBox(height: 16),
        _buildInfoRow(
          icon: Icons.event_available,
          label: 'Ngày xuất dự kiến',
          value: plotData!['expected_harvest'] ?? 'N/A',
          color: Colors.blue[700]!,
        ),
        const SizedBox(height: 16),
        _buildInfoRow(
          icon: Icons.label,
          label: 'Tên lô',
          value: plotData!['name'] ?? 'N/A',
          color: Colors.green[700]!,
        ),
        const SizedBox(height: 16),
        _buildInfoRow(
          icon: Icons.account_tree,
          label: 'Số lượng',
          value: plotData!['tree_count']?.toString() ?? 'N/A',
          color: Colors.orange[700]!,
        ),
        const SizedBox(height: 16),
        _buildInfoRow(
          icon: Icons.local_florist,
          label: 'Giống',
          value: plotData!['variety'] ?? 'N/A',
          color: Colors.purple[700]!,
        ),
      ],
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Row(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: Text(
            '$label: ',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            value,
            style: const TextStyle(fontSize: 16, color: Colors.black87),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }

  void _showInputDialog(BuildContext context) {
    final TextEditingController dateController = TextEditingController();
    final TextEditingController quantityController = TextEditingController();
    DateTime? selectedDate;

    Future<void> _selectExportDate() async {
      final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: DateTime(2020),
        lastDate: DateTime(2100),
        locale: const Locale("vi", "VN"),
      );
      if (picked != null) {
        setState(() {
          selectedDate = picked;
          dateController.text = DateFormat('dd/MM/yyyy').format(picked);
        });
      }
    }

    Future<void> _createExport(String quantity) async {
      try {
        if (selectedDate == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Vui lòng chọn ngày xuất")),
          );
          return;
        }
        final apiDate = DateFormat('yyyy-MM-dd').format(selectedDate!);
        final response = await http.post(
          Uri.parse('http://${_getHost()}:5000/harvest_exports'),
          headers: {"Content-Type": "application/json"},
          body: json.encode({
            "plot_id": widget.plotId,
            "export_date": apiDate,
            "export_quantity": quantity,
          }),
        );
        if (response.statusCode == 200 || response.statusCode == 201) {
          final data = json.decode(response.body);
          setState(() {
            savedDate = data["export_date"];
            savedQuantity = data["export_quantity"].toString();
          });
          _fetchExports();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(data["message"] ?? "Xuất lô thành công")),
          );
        } else {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text("Lỗi: ${response.body}")));
        }
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Lỗi kết nối: $e")));
      }
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Xuất lô"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: dateController,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: "Ngày xuất",
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                onTap: _selectExportDate,
              ),
              TextField(
                controller: quantityController,
                decoration: const InputDecoration(labelText: "Số lượng"),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Hủy"),
            ),
            ElevatedButton(
              onPressed: () {
                if (quantityController.text.isNotEmpty) {
                  _createExport(quantityController.text);
                  Navigator.pop(context);
                }
              },
              child: const Text("Xuất"),
            ),
          ],
        );
      },
    );
  }
}
