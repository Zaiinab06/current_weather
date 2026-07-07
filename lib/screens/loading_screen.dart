import '../models/weather_model.dart'; // <-- Relative import for Model
import '../services/weather.dart'; // <-- Relative import for Weather Service
import 'location_screen.dart'; // <-- Same folder mein hai to direct naam
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

class LoadingScreen extends StatefulWidget {
  @override
  _LoadingScreenState createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  @override
  void initState() {
    super.initState();
    getLocationData();
  }

  void getLocationData() async {
    WeatherModel weatherModel = WeatherModel();

    WeatherData? weatherData = await weatherModel.getLocationWeather();

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          return LocationScreen(loctionWeather: weatherData);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.black,
      body: Center(child: SpinKitRing(color: Colors.white, size: 100.0)),
    );
  }
}
