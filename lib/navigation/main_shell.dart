import 'package:flutter/material.dart';
import '../features/dashboard/dashboard_page.dart';
import '../features/disease/disease_page.dart';
import '../features/monitor/monitor_page.dart';
import '../features/profile/profile_page.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  final _pages = const [
    DashboardPage(),
    MonitorPage(),
    DiseasePage(),
    ProfilePage()
  ];
  @override
  Widget build(BuildContext context) => Scaffold(
        body: IndexedStack(index: _index, children: _pages),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (value) => setState(() => _index = value),
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFFE0F8E8),
          height: 76,
          destinations: const [
            NavigationDestination(
                icon: Icon(Icons.fact_check_outlined),
                selectedIcon: Icon(Icons.fact_check, color: Colors.green),
                label: 'Manage'),
            NavigationDestination(
                icon: Icon(Icons.sensors_outlined),
                selectedIcon: Icon(Icons.sensors, color: Colors.green),
                label: 'Monitor'),
            NavigationDestination(
                icon: Icon(Icons.document_scanner_outlined),
                selectedIcon: Icon(Icons.document_scanner, color: Colors.green),
                label: 'Detect'),
            NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person, color: Colors.green),
                label: 'Me'),
          ],
        ),
      );
}
