class WeatherData {
  final int temperature;
  final int conditionCode;
  final String cityName;
  final int humidity;
  final double windSpeed;
  final double precipitation;

  WeatherData({
    required this.temperature,
    required this.conditionCode,
    required this.cityName,
    required this.humidity,
    required this.windSpeed,
    required this.precipitation,
  });

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    var rawTemp = json['main']['temp'];
    int tempInInt = 0;
    if (rawTemp != null) {
      tempInInt = rawTemp.toDouble().toInt();
    }

    double rain = 0.0;
    if (json['rain'] != null && json['rain']['1h'] != null) {
      rain = json['rain']['1h'].toDouble();
    }

    return WeatherData(
      temperature: tempInInt,
      conditionCode: json['weather'][0]['id'] ?? 0,
      cityName: json['name'] ?? 'Unknown',
      humidity: json['main']['humidity'] ?? 0,
      windSpeed: (json['wind']['speed'] ?? 0).toDouble(),
      precipitation: rain,
    );
  }
}
