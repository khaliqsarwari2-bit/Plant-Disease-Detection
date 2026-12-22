import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/app_constants.dart';
import '../activities/domain/activity_record.dart';
// import '../activities/presentation/activity_cubit.dart';
import '../activities/presentation/activity_pages.dart';
import '../news/news_page.dart';
import '../statistics/statistics_page.dart';
import '../chat/presentation/chat_page.dart';
import 'package:animated_notch_bottom_bar/animated_notch_bottom_bar/animated_notch_bottom_bar.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, this.controller});

  final NotchBottomBarController? controller;
  @override
  Widget build(BuildContext context) => SafeArea(
          child: CustomScrollView(slivers: [
        const SliverPadding(
            padding: EdgeInsets.fromLTRB(22, 24, 22, 18),
            sliver: SliverToBoxAdapter(
                child: Text('Farm Management',
                    style: TextStyle(
                        fontSize: 31,
                        fontWeight: FontWeight.bold,
                        color: AppConstants.ink)))),
        const SliverToBoxAdapter(child: _WeatherCard()),
        SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList.list(children: [
              _DashboardTile(
                  icon: Icons.spa_outlined,
                  title: 'Planting',
                  subtitle: 'Store and view planting activities.',
                  onTap: () => _open(context, ActivityType.planting)),
              _DashboardTile(
                  icon: Icons.agriculture_outlined,
                  title: 'Harvesting',
                  subtitle: 'Store and view harvesting activities.',
                  onTap: () => _open(context, ActivityType.harvesting)),
              _DashboardTile(
                  icon: Icons.newspaper_outlined,
                  title: 'View News',
                  subtitle: 'Agriculture news and useful resources.',
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const NewsPage()))),
              _DashboardTile(
                  icon: Icons.bar_chart_outlined,
                  title: 'View Statistics',
                  subtitle: 'A summary of your farm activities.',
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const StatisticsPage()))),
              _DashboardTile(
                  icon: Icons.smart_toy_outlined,
                  title: 'FarmAssist AI',
                  subtitle:
                      'Ask questions about crops, soil, pests and farm management.',
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const ChatPage()))),
            ])),
      ]));

  void _open(BuildContext context, ActivityType type) => Navigator.push(
      context, MaterialPageRoute(builder: (_) => ActivityHubPage(type: type)));
}

class _WeatherCard extends StatefulWidget {
  const _WeatherCard();
  @override
  State<_WeatherCard> createState() => _WeatherCardState();
}

class _WeatherCardState extends State<_WeatherCard> {
  final _controller = TextEditingController();
  String _city = 'Enter your farm city';
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 0),
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
            gradient:
                LinearGradient(colors: [Color(0xFF0788C8), Color(0xFF20B5E5)])),
        child: Column(children: [
          TextField(
              controller: _controller,
              decoration: InputDecoration(
                  hintText: 'Enter City',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                      icon: const Icon(Icons.arrow_forward),
                      onPressed: _setCity)),
              onSubmitted: (_) => _setCity()),
          const SizedBox(height: 18),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_city,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              const Text('-- °C',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.bold)),
              const Text('Weather service not configured',
                  style: TextStyle(color: Colors.white70, fontSize: 12))
            ]),
            const Icon(Icons.wb_sunny_outlined,
                size: 78, color: AppConstants.ink)
          ])
        ]),
      );
  void _setCity() {
    if (_controller.text.trim().isNotEmpty)
      setState(() => _city = _controller.text.trim());
  }
}

class _DashboardTile extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;
  const _DashboardTile(
      {required this.icon,
      required this.title,
      required this.subtitle,
      required this.onTap});
  @override
  Widget build(BuildContext context) => Card(
      color: const Color(0xFFDCE3E7),
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 14),
      child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              child: Row(children: [
                Icon(icon, size: 48, color: Colors.black),
                const SizedBox(width: 18),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(title,
                          style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppConstants.ink)),
                      Text(subtitle,
                          style: const TextStyle(color: Color(0xFF596267)))
                    ])),
                const Icon(Icons.chevron_right, size: 32)
              ]))));
}
