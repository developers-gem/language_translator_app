import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:language_translator_app/screens/premium_screen.dart';
import 'package:language_translator_app/screens/voice_screens.dart';
import '../profile_screen/profile.dart';
import 'camera_screen.dart';
import 'home_screen.dart';

class RootNavigation extends StatefulWidget {
  @override
  _RootNavigationState createState() => _RootNavigationState();
}

class _RootNavigationState extends State<RootNavigation> {
  int _currentIndex = 0;
  final List<Widget> _pages = [
    HomeScreen(),
    VoiceScreen(),
    CameraScreen(),
    // PremiumScreen(),
    ProfileScreen()
  ];

  @override
  void initState() {
    super.initState();
    // 🔄 Restore system UI before navigating
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.grey,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.translate), label: 'Text'),
          BottomNavigationBarItem(icon: Icon(Icons.mic), label: 'Voice'),
          BottomNavigationBarItem(icon: Icon(Icons.camera_alt), label: 'Camera'),

          // Inside the Column in HomeScreen

          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );

  }
}