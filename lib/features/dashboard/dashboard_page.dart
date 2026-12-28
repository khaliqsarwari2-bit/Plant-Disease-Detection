import 'package:animated_notch_bottom_bar/animated_notch_bottom_bar/animated_notch_bottom_bar.dart';
import 'package:farmer/features/dashboard/util/dashboard_tile.dart';
import 'package:farmer/features/dashboard/util/weather_card.dart';
import 'package:farmer/features/monitor/monitor_page.dart';
import 'package:flutter/material.dart';

import 'package:intl/intl.dart';

import '../../core/constants/app_constants.dart';
import '../activities/domain/activity_record.dart';
import '../activities/presentation/activity_pages.dart';

import '../news/news_page.dart';
import '../statistics/statistics_page.dart';


class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, this.controller});

  final NotchBottomBarController? controller;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'WELCOME TO',
                              style: TextStyle(
                                color: Colors.green.shade700,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2,
                              ),
                            ),
                            const SizedBox(height: 5),
                            const Text(
                              'Farm Management',
                              style: TextStyle(
                                fontSize: 27,
                                fontWeight: FontWeight.bold,
                                color: AppConstants.ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE7F3E9),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.agriculture,
                          color: Color(0xFF287A45),
                          size: 28,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    DateFormat('EEEE, d MMMM yyyy').format(DateTime.now()),
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverToBoxAdapter(
              child: WeatherCard(),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
            sliver: SliverToBoxAdapter(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Farm Activities',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppConstants.ink,
                    ),
                  ),
                  Text(
                    'Manage your farm',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                DashboardTile(
                  icon: Icons.spa_outlined,
                  title: 'Planting',
                  subtitle: 'Store and view planting activities.',
                  color: const Color(0xFFE5F3E8),
                  iconColor: const Color(0xFF2D884B),
                  onTap: () => _open(context, ActivityType.planting),
                ),
                DashboardTile(
                  icon: Icons.agriculture_outlined,
                  title: 'Harvesting',
                  subtitle: 'Store and view harvesting activities.',
                  color: const Color(0xFFFFF1DC),
                  iconColor: const Color(0xFFD58B27),
                  onTap: () => _open(context, ActivityType.harvesting),
                ),
                DashboardTile(
                  icon: Icons.newspaper_outlined,
                  title: 'Agriculture News',
                  subtitle: 'Latest news and useful resources.',
                  color: const Color(0xFFE5EFFB),
                  iconColor: const Color(0xFF3477BB),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const NewsPage(),
                    ),
                  ),
                ),
                DashboardTile(
                  icon: Icons.bar_chart_rounded,
                  title: 'Farm Statistics',
                  subtitle: 'A summary of your farm activities.',
                  color: const Color(0xFFF0EAFB),
                  iconColor: const Color(0xFF8056B5),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const StatisticsPage(),
                    ),
                  ),
                ),
                DashboardTile(
                  icon: Icons.sensors_outlined,
                  title: 'Monitor',
                  subtitle: 'Monitoring you farm.',
                  color: const Color(0xFFE1F4F2),
                  iconColor: const Color(0xFF16877C),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const MonitorPage(),
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  void _open(BuildContext context, ActivityType type) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ActivityHubPage(type: type),
      ),
    );
  }
}