import '../domain/weather_model.dart';

class WeatherState {
  final bool loading;
  final WeatherModel? weather;
  final String? error;

  const WeatherState({
    this.loading = false,
    this.weather,
    this.error,
  });

  WeatherState copyWith({
    bool? loading,
    WeatherModel? weather,
    String? error,
    bool clearError = false,
  }) {
    return WeatherState(
      loading: loading ?? this.loading,
      weather: weather ?? this.weather,
      error: clearError ? null : error ?? this.error,
    );
  }
}
