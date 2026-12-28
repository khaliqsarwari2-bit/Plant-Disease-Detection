import 'package:animated_notch_bottom_bar/animated_notch_bottom_bar/animated_notch_bottom_bar.dart';
import 'package:flutter/material.dart';

import '../features/dashboard/dashboard_page.dart';
import '../features/disease/disease_page.dart';
import '../features/weather/presentation/weather_page.dart';
import '../features/profile/profile_page.dart';
import '../features/chat/presentation/chat_page.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final PageController _pageController = PageController(initialPage: 0);

  final NotchBottomBarController _controller =
      NotchBottomBarController(index: 0);

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> bottomBarPages = [
      DashboardPage(controller: _controller),
      const ChatPage(),
      const DiseasePage(),
      const WeatherPage(),
      const ProfilePage(),
    ];

    return Scaffold(
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: bottomBarPages,
      ),
      extendBody: true,
      bottomNavigationBar: AnimatedNotchBottomBar(
        notchBottomBarController: _controller,
        color: Colors.white,
        showLabel: true,
        textOverflow: TextOverflow.visible,
        maxLine: 1,
        shadowElevation: 5,
        kBottomRadius: 28.0,
        notchColor: Colors.black87,
        removeMargins: false,
        bottomBarWidth: 500,
        showShadow: false,
        durationInMilliSeconds: 300,
        elevation: 1,
        kIconSize: 24.0,
        itemLabelStyle: const TextStyle(fontSize: 10),
        bottomBarItems: const [
          BottomBarItem(
            inActiveItem: Icon(
              Icons.fact_check_outlined,
              color: Colors.blueGrey,
            ),
            activeItem: Icon(
              Icons.fact_check,
              color: Colors.blueAccent,
            ),
            itemLabel: 'Manage',
          ),
          BottomBarItem(
            inActiveItem: Icon(
              Icons.smart_toy_outlined,
              color: Colors.blueGrey,
            ),
            activeItem: Icon(
              Icons.smart_toy,
              color: Colors.blueAccent,
            ),
            itemLabel: 'AI Chat',
          ),
          BottomBarItem(
            inActiveItem: Icon(
              Icons.document_scanner_outlined,
              color: Colors.blueGrey,
            ),
            activeItem: Icon(
              Icons.document_scanner,
              color: Colors.blueAccent,
            ),
            itemLabel: 'Detect',
          ),
          BottomBarItem(
            inActiveItem: Icon(
              Icons.cloud_outlined,
              color: Colors.blueGrey,
            ),
            activeItem: Icon(
              Icons.cloud,
              color: Colors.blueAccent,
            ),
            itemLabel: 'Weather',
          ),
          BottomBarItem(
            inActiveItem: Icon(
              Icons.person_outline,
              color: Colors.blueGrey,
            ),
            activeItem: Icon(
              Icons.person,
              color: Colors.blueAccent,
            ),
            itemLabel: 'Me',
          ),
        ],
        onTap: (index) {
          if (index >= 0 && index < bottomBarPages.length) {
            _pageController.jumpToPage(index);
          }
        },
      ),
    );
  }
}
