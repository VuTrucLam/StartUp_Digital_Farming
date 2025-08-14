import 'package:flutter/material.dart';

class SettingsPage extends StatefulWidget {
  @override
  _SettingsPageState createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  // ==== TƯỚI NƯỚC TỰ ĐỘNG ====
  bool autoWatering = false;
  String wateringFrequency = "Mỗi ngày";
  TimeOfDay wateringTime = TimeOfDay(hour: 6, minute: 0);
  String waterAmount = "5 lít";

  // ==== GIÁM SÁT ====
  bool liveMonitoring = true;
  String updateInterval = "1 phút";
  String alertTemp = "35°C";
  String alertAirHumidity = "80%";
  String alertSoilHumidity = "30%";

  // ==== HỆ THỐNG ====
  String language = "Tiếng Việt";
  String theme = "Sáng";
  bool autoBackup = true;
  bool autoSync = true;

  // ==== THÔNG TIN ỨNG DỤNG ====
  String version = "1.0.0";
  String lastUpdate = "10/08/2025";
  String storage = "25 MB";

  final Color green = Color(0xFF00C853);
  final Color greyBorder = Colors.grey.shade300;

  Future<void> pickTime() async {
    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: wateringTime,
    );
    if (picked != null) {
      setState(() {
        wateringTime = picked;
      });
    }
  }

  Widget buildSwitchTile(String title, bool value, Function(bool) onChanged) {
    return SwitchListTile(
      value: value,
      onChanged: onChanged,
      title: Text(title, style: TextStyle(fontWeight: FontWeight.w500)),
      activeColor: green,
    );
  }

  Widget buildDropdownTile(String title, String value, List<String> options, Function(String?) onChanged) {
    return ListTile(
      title: Text(title),
      trailing: DropdownButton<String>(
        value: value,
        items: options
            .map((e) => DropdownMenuItem<String>(value: e, child: Text(e)))
            .toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget buildTextFieldTile(String title, String value, Function(String) onChanged) {
    return ListTile(
      title: Text(title),
      trailing: SizedBox(
        width: 80,
        child: TextField(
          decoration: InputDecoration(
            border: OutlineInputBorder(),
            isDense: true,
          ),
          textAlign: TextAlign.center,
          controller: TextEditingController(text: value),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget buildSection(String title, IconData icon, List<Widget> children) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: greyBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: green),
              SizedBox(width: 8),
              Text(title,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Cài Đặt", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            // ==== TƯỚI NƯỚC TỰ ĐỘNG ====
            buildSection("Tưới Nước Tự Động", Icons.water_drop, [
              buildSwitchTile("Bật chế độ tự động", autoWatering,
                  (val) => setState(() => autoWatering = val)),
              buildDropdownTile("Tần suất tưới", wateringFrequency, [
                "Mỗi ngày",
                "2 ngày/lần",
                "1 tuần/lần"
              ], (val) => setState(() => wateringFrequency = val ?? wateringFrequency)),
              ListTile(
                title: Text("Giờ tưới"),
                trailing: TextButton(
                  onPressed: pickTime,
                  child: Text("${wateringTime.format(context)}"),
                ),
              ),
              buildDropdownTile("Lượng nước", waterAmount,
                  ["3 lít", "5 lít", "10 lít"],
                  (val) => setState(() => waterAmount = val ?? waterAmount)),
            ]),

            // ==== GIÁM SÁT ====
            buildSection("Giám Sát", Icons.remove_red_eye, [
              buildSwitchTile("Theo dõi thời gian thực", liveMonitoring,
                  (val) => setState(() => liveMonitoring = val)),
              buildDropdownTile("Khoảng thời gian cập nhật", updateInterval,
                  ["30 giây", "1 phút", "5 phút"],
                  (val) => setState(() => updateInterval = val ?? updateInterval)),
              buildTextFieldTile("Ngưỡng nhiệt độ cảnh báo", alertTemp,
                  (val) => setState(() => alertTemp = val)),
              buildTextFieldTile("Ngưỡng độ ẩm không khí", alertAirHumidity,
                  (val) => setState(() => alertAirHumidity = val)),
              buildTextFieldTile("Ngưỡng độ ẩm đất", alertSoilHumidity,
                  (val) => setState(() => alertSoilHumidity = val)),
            ]),

            // ==== HỆ THỐNG ====
            buildSection("Hệ Thống", Icons.settings, [
              buildDropdownTile("Ngôn ngữ", language,
                  ["Tiếng Việt", "English"],
                  (val) => setState(() => language = val ?? language)),
              buildDropdownTile("Giao diện", theme,
                  ["Sáng", "Tối"],
                  (val) => setState(() => theme = val ?? theme)),
              buildSwitchTile("Sao lưu tự động", autoBackup,
                  (val) => setState(() => autoBackup = val)),
              buildSwitchTile("Đồng bộ dữ liệu", autoSync,
                  (val) => setState(() => autoSync = val)),
            ]),

            // ==== THÔNG TIN ỨNG DỤNG ====
            buildSection("Thông Tin Ứng Dụng", Icons.info, [
              ListTile(
                title: Text("Phiên bản"),
                trailing: Text(version),
              ),
              ListTile(
                title: Text("Ngày cập nhật cuối"),
                trailing: Text(lastUpdate),
              ),
              ListTile(
                title: Text("Dung lượng"),
                trailing: Text(storage),
              ),
              ListTile(
                title: Text("Kiểm tra cập nhật"),
                trailing: Icon(Icons.chevron_right),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Đang kiểm tra bản cập nhật...")),
                  );
                },
              ),
              ListTile(
                title: Text("Xuất dữ liệu"),
                trailing: Icon(Icons.chevron_right),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Đang xuất dữ liệu...")),
                  );
                },
              ),
              ListTile(
                title: Text("Xóa tất cả dữ liệu"),
                trailing: Icon(Icons.delete_forever, color: Colors.red),
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text("Xác nhận"),
                      content: Text("Bạn có chắc muốn xóa toàn bộ dữ liệu?"),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text("Hủy")),
                        TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content: Text("Đã xóa tất cả dữ liệu!")),
                              );
                            },
                            child: Text("Xóa", style: TextStyle(color: Colors.red))),
                      ],
                    ),
                  );
                },
              ),
            ]),
          ],
        ),
      ),
    );
  }
}
