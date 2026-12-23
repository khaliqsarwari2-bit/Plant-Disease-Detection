import 'package:animated_notch_bottom_bar/animated_notch_bottom_bar/animated_notch_bottom_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_constants.dart';
import '../activities/domain/activity_record.dart';
import '../activities/presentation/activity_pages.dart';
import '../chat/presentation/chat_page.dart';
import '../news/news_page.dart';
import '../statistics/statistics_page.dart';
import '../weather/data/weather_repository.dart';
import '../weather/domain/weather_model.dart';
import '../weather/presentation/weather_cubit.dart';
import '../weather/presentation/weather_state.dart';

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
              child: _WeatherCard(),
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
                _DashboardTile(
                  icon: Icons.spa_outlined,
                  title: 'Planting',
                  subtitle: 'Store and view planting activities.',
                  color: const Color(0xFFE5F3E8),
                  iconColor: const Color(0xFF2D884B),
                  onTap: () => _open(context, ActivityType.planting),
                ),
                _DashboardTile(
                  icon: Icons.agriculture_outlined,
                  title: 'Harvesting',
                  subtitle: 'Store and view harvesting activities.',
                  color: const Color(0xFFFFF1DC),
                  iconColor: const Color(0xFFD58B27),
                  onTap: () => _open(context, ActivityType.harvesting),
                ),
                _DashboardTile(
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
                _DashboardTile(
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
                _DashboardTile(
                  icon: Icons.smart_toy_outlined,
                  title: 'FarmAssist AI',
                  subtitle: 'Ask AI about crops, soil and farm management.',
                  color: const Color(0xFFE1F4F2),
                  iconColor: const Color(0xFF16877C),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ChatPage(),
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

class _WeatherCard extends StatefulWidget {
  const _WeatherCard();

  @override
  State<_WeatherCard> createState() => _WeatherCardState();
}

class _WeatherCardState extends State<_WeatherCard> {
  final TextEditingController _controller = TextEditingController();

  String _city = 'Frankfurt';
  String _country = 'Germany';
  bool _searching = false;
  String? _searchError;

  static const double _defaultLatitude = 50.1109;
  static const double _defaultLongitude = 8.6821;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<WeatherCubit>().loadWeather(
            latitude: _defaultLatitude,
            longitude: _defaultLongitude,
          );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _searchCity() async {
    final query = _controller.text.trim();

    if (query.isEmpty) return;

    setState(() {
      _searching = true;
      _searchError = null;
    });

    try {
      final locations =
          await context.read<WeatherRepository>().searchCity(query);

      if (!mounted) return;

      if (locations.isEmpty) {
        setState(() {
          _searchError = 'City not found. Try another name.';
          _searching = false;
        });
        return;
      }

      if (locations.length == 1) {
        await _selectCity(locations.first);
      } else {
        setState(() => _searching = false);
        await _showCityChoices(locations);
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _searchError = 'Could not search city. Check your connection.';
        _searching = false;
      });
    }
  }

  Future<void> _showCityChoices(
    List<WeatherLocation> locations,
  ) async {
    final selected = await showModalBottomSheet<WeatherLocation>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Select your city',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ...locations.map(
                (location) => ListTile(
                  leading: const Icon(Icons.location_on_outlined),
                  title: Text(location.name),
                  subtitle: Text(location.country),
                  onTap: () => Navigator.pop(context, location),
                ),
              ),
            ],
          ),
        );
      },
    );

    if (selected != null && mounted) {
      await _selectCity(selected);
    }
  }

  Future<void> _selectCity(WeatherLocation location) async {
    setState(() {
      _city = location.name;
      _country = location.country;
      _searching = false;
      _searchError = null;
    });

    await context.read<WeatherCubit>().loadWeather(
          latitude: location.latitude,
          longitude: location.longitude,
        );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF176B43),
            Color(0xFF26965D),
            Color(0xFF43B879),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF176B43).withValues(alpha: 0.22),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.cloud_outlined, color: Colors.white),
              SizedBox(width: 8),
              Text(
                'FARM WEATHER',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
              Spacer(),
              Icon(Icons.location_on, color: Colors.white70, size: 18),
            ],
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _controller,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _searchCity(),
            decoration: InputDecoration(
              hintText: 'Search your farm city',
              hintStyle: TextStyle(color: Colors.grey.shade600),
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searching
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : IconButton(
                      onPressed: _searchCity,
                      icon: const Icon(Icons.arrow_forward),
                    ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          if (_searchError != null) ...[
            const SizedBox(height: 8),
            Text(
              _searchError!,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
              ),
            ),
          ],
          const SizedBox(height: 22),
          BlocBuilder<WeatherCubit, WeatherState>(
            builder: (context, state) {
              final weather = state.weather;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$_city, $_country',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (state.loading && weather == null)
                    const SizedBox(
                      height: 100,
                      child: Center(
                        child: CircularProgressIndicator(
                          color: Colors.white,
                        ),
                      ),
                    )
                  else if (state.error != null && weather == null)
                    _weatherError(state.error!)
                  else if (weather != null)
                    _weatherDetails(weather)
                  else
                    const Text(
                      'Weather data unavailable',
                      style: TextStyle(color: Colors.white70),
                    ),
                  if (state.loading && weather != null)
                    const Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: LinearProgressIndicator(
                        color: Colors.white,
                        backgroundColor: Colors.white24,
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          const Align(
            alignment: Alignment.centerRight,
            child: Text(
              'Powered by Open-Meteo',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _weatherDetails(WeatherModel weather) {
    final current = weather.current;

    return Column(
      children: [
        Row(
          children: [
            const Icon(
              Icons.wb_sunny_outlined,
              size: 58,
              color: Colors.white,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${current.temperature.toStringAsFixed(1)}°C',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 38,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Updated ${DateFormat('HH:mm').format(current.time)}',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(
              child: _weatherMetric(
                Icons.water_drop_outlined,
                'Humidity',
                '${current.humidity}%',
              ),
            ),
            Expanded(
              child: _weatherMetric(
                Icons.air,
                'Wind',
                '${current.windSpeed.toStringAsFixed(1)} km/h',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _weatherMetric(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: Colors.white70, size: 23),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 11,
              ),
            ),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _weatherError(String error) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.cloud_off_outlined,
          color: Colors.white,
          size: 38,
        ),
        const SizedBox(height: 8),
        const Text(
          'Weather service unavailable',
          style: TextStyle(color: Colors.white),
        ),
        Text(
          error,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

class _DashboardTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final Color iconColor;
  final VoidCallback onTap;

  const _DashboardTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 1,
      shadowColor: Colors.black.withValues(alpha: 0.05),
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(17),
                ),
                child: Icon(
                  icon,
                  size: 29,
                  color: iconColor,
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: AppConstants.ink,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 17,
                color: Colors.grey.shade500,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
