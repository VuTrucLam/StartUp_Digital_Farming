import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

// Các màn hình
import 'screens/chat_ai.dart';
import 'screens/lo.dart';
import 'screens/login.dart';
import 'screens/overview.dart';
import 'screens/growth_tracking.dart';
import 'screens/diary.dart';
import 'screens/garden_map.dart';
import 'screens/register.dart';
import 'screens/setting.dart';
import 'screens/splash_screen.dart';
import 'screens/profile.dart';

// Notification mới
import 'screens/notifications.dart'; // ✅ NotificationPage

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
      initialRoute: '/splash',
      routes: {
        '/splash': (context) => SplashScreen(),
        '/home': (context) => HomeScreen(),
        '/login': (context) => LoginPage(),
        '/register': (context) => RegisterPage(),
        '/notifications': (context) => const NotificationPage(),
        '/settings': (context) => SettingsPage(),
        '/lo': (context) => LoPage(),
      },
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', ''), // English
        Locale('vi', 'VN'), // Tiếng Việt
      ],
    );
  }
}

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  String apiMessage = "";
  String username = "";
  bool _isLoggedIn = false;
  String? plotId; // plot_id lấy từ SharedPreferences
  String? plotName;

  // Các màn hình sẽ được cập nhật động để truyền plotId
  List<Widget> _screens = [];

  @override
  void initState() {
    super.initState();
    _fetchApiData();
    _checkLoginStatus();
    _loadSelectedPlot();
  }

  // Lấy plot_id đã lưu trong SharedPreferences
  Future<void> _loadSelectedPlot() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      plotId = prefs.getString('selected_plot_id');
      plotName = prefs.getString('selected_plot_name');
      _screens = [
        OverviewScreen(plotId: plotId ?? ""),
        GrowthTrackingPage(plotId: plotId ?? ""),
        DiaryPage(plotId: plotId ?? ""),
        const NotificationPage(),
        ChatAIPage(),
        GardenMapPage(),
      ];
    });
  }

  Future<void> _fetchApiData() async {
    try {
      var url = Uri.parse("http://192.168.1.4:5000/hello"); // Địa chỉ backend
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

  // Khi bấm tab
  void _onItemTapped(int index) async {
    if (index == 2) {
      // Tab "Nhật ký"
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? selectedPlotId = prefs.getString('selected_plot_id');
      setState(() {
        plotId = selectedPlotId ?? "";
        _screens[2] = DiaryPage(plotId: plotId!);
      });
    }
    if (index == 0) {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? selectedPlotId = prefs.getString('selected_plot_id');
      setState(() {
        plotId = selectedPlotId ?? "";
        _screens[0] = OverviewScreen(plotId: plotId!);
      });
    }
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
            Text(
              plotName != null && plotName!.isNotEmpty
                  ? 'Quản lý lô: $plotName'
                  : 'Quản lý lô',
              style: const TextStyle(fontSize: 20),
            ),
          ],
        ),
        backgroundColor: const Color.fromARGB(255, 109, 205, 117),
        actions: [
          if (_isLoggedIn)
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    username,
                    style: const TextStyle(fontSize: 16, color: Colors.white),
                  ),
                  IconButton(
                    icon: const Icon(Icons.person, color: Colors.white),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ProfilePage(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.person, color: Colors.white),
              onPressed: () {
                Navigator.pushNamed(context, '/login');
              },
            ),

          IconButton(
            icon: const Icon(Icons.notifications, color: Colors.white),
            onPressed: () {
              Navigator.pushNamed(context, '/notifications');
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => SettingsPage()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.forest, color: Colors.white),
            onPressed: () {
              Navigator.pushNamed(context, '/lo');
            },
            tooltip: 'Quản lý Lô',
          ),
        ],
      ),
      body: IndexedStack(index: _selectedIndex, children: _screens),
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Tổng quan'),
          BottomNavigationBarItem(
            icon: Icon(Icons.auto_graph),
            label: 'Theo dõi sinh trưởng',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'Nhật ký',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: 'Cảnh báo',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: _onItemTapped,
      ),
    );
  }
}
