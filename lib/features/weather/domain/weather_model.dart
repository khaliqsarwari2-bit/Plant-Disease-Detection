class WeatherLocation {
  final String name;
  final String country;
  final double latitude;
  final double longitude;

  const WeatherLocation({
    required this.name,
    required this.country,
    required this.latitude,
    required this.longitude,
  });

  factory WeatherLocation.fromJson(Map<String, dynamic> json) {
    return WeatherLocation(
      name: json['name'] as String,
      country: (json['country'] as String?) ?? '',
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );
  }
}

class WeatherCurrent {
  final DateTime time;
  final double temperature;
  final double windSpeed;
  final int humidity;

  const WeatherCurrent({
    required this.time,
    required this.temperature,
    required this.windSpeed,
    required this.humidity,
  });

  factory WeatherCurrent.fromJson(Map<String, dynamic> json) {
    return WeatherCurrent(
      time: DateTime.parse(json['time'] as String),
      temperature: (json['temperature_2m'] as num).toDouble(),
      windSpeed: (json['wind_speed_10m'] as num).toDouble(),
      humidity: (json['relative_humidity_2m'] as num).toInt(),
    );
  }
}

class HourlyWeather {
  final DateTime time;
  final double temperature;
  final int humidity;
  final double windSpeed;

  const HourlyWeather({
    required this.time,
    required this.temperature,
    required this.humidity,
    required this.windSpeed,
  });
}

class WeatherModel {
  final WeatherCurrent current;
  final List<HourlyWeather> hourly;

  const WeatherModel({
    required this.current,
    required this.hourly,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    final currentJson = json['current'] as Map<String, dynamic>;
    final hourlyJson = json['hourly'] as Map<String, dynamic>;

    final times = hourlyJson['time'] as List;
    final temperatures = hourlyJson['temperature_2m'] as List;
    final humidities = hourlyJson['relative_humidity_2m'] as List;
    final windSpeeds = hourlyJson['wind_speed_10m'] as List;

    final hourly = List.generate(times.length, (index) {
      return HourlyWeather(
        time: DateTime.parse(times[index] as String),
        temperature: (temperatures[index] as num).toDouble(),
        humidity: (humidities[index] as num).toInt(),
        windSpeed: (windSpeeds[index] as num).toDouble(),
      );
    });

    return WeatherModel(
      current: WeatherCurrent.fromJson(currentJson),
      hourly: hourly,
    );
  }
}
