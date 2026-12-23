import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/weather_repository.dart';
import 'weather_state.dart';

class WeatherCubit extends Cubit<WeatherState> {
  final WeatherRepository repository;

  WeatherCubit(this.repository) : super(const WeatherState());

  Future<void> loadWeather({
    required double latitude,
    required double longitude,
  }) async {
    emit(state.copyWith(loading: true, clearError: true));

    try {
      final weather = await repository.getWeather(
        latitude: latitude,
        longitude: longitude,
      );

      emit(WeatherState(weather: weather));
    } catch (e) {
      emit(
        WeatherState(
          weather: state.weather,
          error: e.toString(),
        ),
      );
    }
  }

  @override
  Future<void> close() {
    repository.dispose();
    return super.close();
  }
}
