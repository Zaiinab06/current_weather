class WeatherData {
  final int temperature;
  final int conditionCode;
  final String cityName;

  WeatherData({
    required this.temperature,
    required this.conditionCode,
    required this.cityName,
  });

  // Factory constructor: Jo OpenWeather ke raw JSON (Map) ko accept karega aur class ka object banaye ga
  factory WeatherData.fromJson(Map<String, dynamic> json) {
    var rawTemp = json['main']['temp'];
    int tempInInt = 0;

    if (rawTemp != null) {
      tempInInt = rawTemp.toDouble().toInt();
    }

    return WeatherData(
      temperature: tempInInt,
      conditionCode: json['weather'][0]['id'] ?? 0,
      cityName: json['name'] ?? 'Unknown',
    );
  }
}
