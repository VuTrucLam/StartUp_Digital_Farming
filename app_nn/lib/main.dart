import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart'; // Thêm để lưu và kiểm tra trạng thái đăng nhập

import 'screens/alert.dart';
import 'screens/chat_ai.dart';
import 'screens/lo.dart';
import 'screens/login.dart';
import 'screens/notifications.dart';
import 'screens/overview.dart';
import 'screens/alike.dart';
import 'screens/diary.dart';
import 'screens/garden_map.dart';
import 'screens/register.dart';
import 'screens/setting.dart';
import 'screens/splash_screen.dart'; // Thêm file SplashScreen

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
      initialRoute: '/splash', // Đặt SplashScreen làm màn hình khởi đầu
      routes: {
        '/splash': (context) => SplashScreen(), // Thêm route cho SplashScreen
        '/home': (context) => HomeScreen(),
        '/login': (context) => LoginPage(),
        '/register': (context) => RegisterPage(),
        '/notifications': (context) => NotificationsPage(),
        '/settings': (context) => SettingsPage(),
        '/lo':(context) => LoPage(),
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
  String apiMessage = ""; // Lưu dữ liệu trả về từ API
  String username = ""; // Lưu username của người dùng
  bool _isLoggedIn = false; // Trạng thái đăng nhập

  // Hàm kiểm tra trạng thái đăng nhập khi khởi động (đã di chuyển sang SplashScreen)
  // Future<void> _checkLoginStatus() async { ... }

  // Hàm gọi API Flask
  Future<void> _fetchApiData() async {
    try {
      var url = Uri.parse("http://192.168.1.4:5000/hello"); // Đổi thành IP của bạn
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

  // Hàm đăng xuất
  Future<void> _logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('username');
    await prefs.remove('user_id');
    setState(() {
      username = "";
      _isLoggedIn = false;
    });
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  void initState() {
    super.initState();
    _fetchApiData(); // Gọi API khi app mở
    _checkLoginStatus(); // Kiểm tra trạng thái đăng nhập (giữ lại để cập nhật UI)
  }

  // Hàm kiểm tra trạng thái đăng nhập (giữ lại để đồng bộ UI)
  Future<void> _checkLoginStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? savedUsername = prefs.getString('username');
    if (savedUsername != null) {
      setState(() {
        username = savedUsername;
        _isLoggedIn = true;
      });
    }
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
              'API Message: $apiMessage',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
        backgroundColor: const Color.fromARGB(255, 109, 205, 117),
        actions: [
          if (_isLoggedIn)
            Padding(
              padding: EdgeInsets.only(right: 16.0),
              child: Row(
                children: [
                  Text(
                    username,
                    style: TextStyle(fontSize: 16, color: Colors.white),
                  ),
                  IconButton(
                    icon: Icon(Icons.logout, color: Colors.white),
                    onPressed: _logout,
                  ),
                ],
              ),
            )
          else
            IconButton(
              icon: Icon(Icons.person, color: Colors.white),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => LoginPage()),
                );
              },
            ),
          IconButton(
            icon: Icon(Icons.notifications, color: Colors.white),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => NotificationsPage(),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.settings, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => SettingsPage()),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.forest, color: Colors.white),
            onPressed: () {
              Navigator.pushNamed(context, '/lo');
            },
            tooltip: 'Quản lý Lô',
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