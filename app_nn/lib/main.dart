import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; // ✅ Thêm thư viện gọi API
import 'dart:convert'; // ✅ Dùng để xử lý JSON

import 'screens/alert.dart';
import 'screens/chat_ai.dart';
import 'screens/login.dart';
import 'screens/notifications.dart';
import 'screens/overview.dart';
import 'screens/alike.dart';
import 'screens/diary.dart';
import 'screens/garden_map.dart';
import 'screens/register.dart';
import 'screens/setting.dart';

void main() {
  runApp(AgricultureApp());
}

class AgricultureApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Ứng dụng Nông nghiệp',
      theme: ThemeData(primarySwatch: Colors.green, fontFamily: 'Roboto'),
      initialRoute: '/home', // Đặt HomeScreen làm màn hình khởi đầu
      routes: {
        '/home': (context) => HomeScreen(), // Định nghĩa route /home
        '/login': (context) => LoginPage(),
        '/register': (context) => RegisterPage(),
        '/notifications': (context) => NotificationsPage(),
        '/settings': (context) => SettingsPage(),
        // Có thể thêm các route khác nếu cần
      },
    );
  }
}

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  String apiMessage = ""; // ✅ Lưu dữ liệu trả về từ API

  // Hàm gọi API Flask
  Future<void> _fetchApiData() async {
    try {
      var url = Uri.parse("http://192.168.1.4:5000/hello"); // ✅ Đổi thành IP của bạn
      var response = await http.get(url);

      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        setState(() {
          apiMessage = data["message"];
        });
      } else {
        setState(() {
          apiMessage = "Lỗi API: ${response.statusCode}";
        });
      }
    } catch (e) {
      setState(() {
        apiMessage = "Không kết nối được API: $e";
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchApiData(); // ✅ Gọi API khi app mở
  }

  // Danh sách các màn hình
  final List<Widget> _screens = [
    OverviewScreen(),
    alike(),
    DiaryPage(),
    AlertPage(),
    ChatAIPage(),
    GardenMapPage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Hỗ Trợ Tư Vấn Cây'),
            Text(
              'API Message: $apiMessage', // ✅ Hiển thị API
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
        backgroundColor: const Color.fromARGB(255, 109, 205, 117),
        actions: [
          IconButton(
            icon: Icon(Icons.notifications),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => NotificationsPage(),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => SettingsPage()),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.person),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => LoginPage()),
              );
            },
          ),
        ],
      ),
      body: IndexedStack(index: _selectedIndex, children: _screens),
      bottomNavigationBar: BottomNavigationBar(
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Tổng quan'),
          BottomNavigationBarItem(icon: Icon(Icons.grain), label: 'Giống'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: 'Nhật ký'),
          BottomNavigationBarItem(icon: Icon(Icons.warning), label: 'Cảnh báo'),
          BottomNavigationBarItem(icon: Icon(Icons.chat), label: 'AI Chat'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Sơ đồ'),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.green[700],
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: _onItemTapped,
      ),
    );
  }
}