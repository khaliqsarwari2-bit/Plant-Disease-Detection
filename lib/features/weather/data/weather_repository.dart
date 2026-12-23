import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/weather_model.dart';

class WeatherRepository {
  final http.Client client;

  WeatherRepository({http.Client? client}) : client = client ?? http.Client();

  Future<List<WeatherLocation>> searchCity(String city) async {
    final uri = Uri.https(
      'geocoding-api.open-meteo.com',
      '/v1/search',
      {
        'name': city,
        'count': '5',
        'language': 'en',
        'format': 'json',
      },
    );

    final response = await client.get(uri).timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('City search failed: ${response.statusCode}');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final results = json['results'] as List? ?? [];

    return results
        .map(
          (item) => WeatherLocation.fromJson(
            item as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  Future<WeatherModel> getWeather({
    required double latitude,
    required double longitude,
  }) async {
    final uri = Uri.https(
      'api.open-meteo.com',
      '/v1/forecast',
      {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'current': 'temperature_2m,relative_humidity_2m,wind_speed_10m',
        'hourly': 'temperature_2m,relative_humidity_2m,wind_speed_10m',
        'timezone': 'auto',
        'forecast_days': '2',
      },
    );

    final response = await client.get(uri, headers: {
      'Accept': 'application/json'
    }).timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Weather API error: ${response.statusCode}');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;

    if (json['current'] == null || json['hourly'] == null) {
      throw Exception('Invalid weather response');
    }

    return WeatherModel.fromJson(json);
  }

  void dispose() {
    client.close();
  }
}
