import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:farmer/features/weather/presentation/weather_cubit.dart';
import 'package:farmer/features/weather/data/weather_repository.dart';
import 'package:farmer/features/weather/presentation/weather_state.dart';
import 'package:farmer/features/weather/domain/weather_model.dart';


class WeatherCard extends StatefulWidget {
  const WeatherCard();

  @override
  State<WeatherCard> createState() => _WeatherCardState();
}

class _WeatherCardState extends State<WeatherCard> {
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
