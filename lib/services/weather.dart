import 'package:current_weather/models/weather_model.dart';
import 'package:current_weather/services/location.dart';
import 'package:current_weather/services/networking.dart';

const apiKey = '98f9535010b6af679485db54ec173d59';
const openWeatherURL = 'https://api.openweathermap.org/data/2.5/weather';

// YEH CLASS MISSING THI AAP KE CODE MEIN
class WeatherModel {
  // 1. City Name se weather lana (Search ke liye)
  Future<WeatherData?> getCityWeather(String cityName) async {
    NetworkHelper networkHelper = NetworkHelper(
      '$openWeatherURL?q=$cityName&appid=$apiKey&units=metric',
    );
    var rawData = await networkHelper.getData();
    if (rawData != null) {
      return WeatherData.fromJson(rawData);
    }
    return null;
  }

  // 2. Live GPS Location se weather lana
  Future<WeatherData?> getLocationWeather() async {
    Location location = Location();
    String? error = await location.getCurrentLocation();

    if (error != null) {
      return WeatherData(temperature: 0, conditionCode: 999, cityName: error);
    }

    NetworkHelper networkHelper = NetworkHelper(
      '$openWeatherURL?lat=${location.latitude}&lon=${location.longitude}&appid=$apiKey&units=metric',
    );

    var rawData = await networkHelper.getData();
    if (rawData != null) {
      return WeatherData.fromJson(rawData);
    }
    return null;
  }

  String getWeatherIcon(int condition) {
    if (condition < 300) return '🌩️';
    if (condition < 400) return '🌧️';
    if (condition < 600) return '☔';
    if (condition < 700) return '❄️';
    if (condition < 800) return '🌫️';
    if (condition == 800) return '☀️';
    if (condition <= 804) return '☁️';
    return '🤷‍';
  }

  String getMessage(int temp) {
    if (temp > 25) return 'It\'s 🍦 time';
    if (temp > 15) return 'Time for 👕';
    return 'You\'ll need 🧣 and 🧤';
  }
}
