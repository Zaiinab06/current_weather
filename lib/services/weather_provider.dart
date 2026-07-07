import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/weather_model.dart';
import 'weather.dart';

class WeatherNotifier extends AutoDisposeAsyncNotifier<WeatherData?> {
  final WeatherModel _weatherModel = WeatherModel();

  @override
  Future<WeatherData?> build() async {
    try {
      return await _weatherModel.getLocationWeather().timeout(
        const Duration(seconds: 8),
        onTimeout: () => throw 'GPS Timeout. Please check location settings.',
      );
    } catch (e) {
      return WeatherData(
        temperature: 0,
        conditionCode: 999,
        cityName: 'Connection delayed. Try again.',
        humidity: 0,
        windSpeed: 0.0,
        precipitation: 0.0,
      );
    }
  }

  Future<void> fetchCityWeather(String cityName) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      return await _weatherModel.getCityWeather(cityName);
    });
  }

  Future<void> fetchCurrentLocationWeather() async {
    state = const AsyncValue.loading();

    try {
      final data = await _weatherModel.getLocationWeather().timeout(
        const Duration(seconds: 7),
        onTimeout: () => throw 'Location service timed out.',
      );
      state = AsyncValue.data(data);
    } catch (e, stack) {
      state = AsyncValue.data(
        WeatherData(
          temperature: 0,
          conditionCode: 999,
          cityName:
              'GPS signal is weak. Try turning location OFF and ON again.',
          humidity: 0,
          windSpeed: 0.0,
          precipitation: 0.0,
        ),
      );
    }
  }
}

final weatherProvider =
    AsyncNotifierProvider.autoDispose<WeatherNotifier, WeatherData?>(() {
      return WeatherNotifier();
    });
