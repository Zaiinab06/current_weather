import 'dart:convert';
import 'package:current_weather/utilities/constant.dart';
import 'package:flutter/material.dart';
import 'package:current_weather/services/weather.dart'; // WeatherModel ki file ka sahi import

class LocationScreen extends StatefulWidget {
  final loctionWeather;
  LocationScreen({this.loctionWeather});
  @override
  _LocationScreenState createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  WeatherModel weather = WeatherModel();

  int temperature = 0;
  String weatherIcon = '';
  String weatherMessage = '';
  String cityName = '';

  @override
  void initState() {
    super.initState();
    updateUI(widget.loctionWeather);
  }

  void updateUI(dynamic weatherData) {
    setState(() {
      if (weatherData == null) {
        temperature = 0;
        weatherIcon = '❌';
        weatherMessage = 'Unable to get data';
        cityName = 'Unknown';
        return;
      }

      var rawTemp = weatherData['main']['temp'];
      if (rawTemp != null) {
        double temp = rawTemp.toDouble();
        // Agar Kelvin mein data hai toh Celsius mein badlein
        if (temp > 100) {
          temp = temp - 273.15;
        }
        temperature = temp.toInt();
      } else {
        temperature = 0;
      }

      int conditionCode = weatherData['weather'][0]['id'];
      cityName = weatherData['name'];

      weatherIcon = weather.getWeatherIcon(conditionCode);
      weatherMessage = weather.getMessage(temperature);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset:
          false, // Keyboard khulne par bhi UI kharab nahi hoga
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('images/bg4.jpg'),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(
                0.55,
              ), // Background overlay dark kiya taake font nikhre
              BlendMode.darken,
            ),
          ),
        ),
        constraints: BoxConstraints.expand(),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // 1. Top Bar Buttons (Icons)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10.0,
                  vertical: 5.0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    TextButton(
                      onPressed: () {},
                      child: Icon(
                        Icons.near_me,
                        size: 50.0,
                        color: Colors.white,
                      ),
                    ),
                    TextButton(
                      onPressed: () {},
                      child: Icon(
                        Icons.location_city,
                        size: 50.0,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),

              // 2. Temperature and Weather Icon (Top-Left Fixed & Smaller Font)
              Padding(
                padding: EdgeInsets.only(
                  left: 35.0,
                  top: 15.0,
                  right: 35.0,
                ), // Perfect margins
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          '$temperature°',
                          style: kTempTextStyle.copyWith(
                            fontWeight: FontWeight.w800,
                            fontSize:
                                65.0, // <-- Font size 85 se chota karke 65 kar diya!
                          ),
                        ),
                        SizedBox(width: 12.0),
                        Text(
                          '$weatherIcon',
                          style: TextStyle(
                            fontSize:
                                45.0, // <-- Sun icon ka size bhi chota karke 45 kar diya!
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Spacer lagane se screen lock rahegi aur card neeche push ho jayega bina scroll ke
              Spacer(),

              // 3. Bottom Premium Glassmorphism Card for Message
              Padding(
                padding: EdgeInsets.only(left: 24.0, right: 24.0, bottom: 40.0),
                child: Container(
                  padding: EdgeInsets.all(20.0),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(24.0),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.25),
                      width: 1.0,
                    ),
                  ),
                  child: Text(
                    "$weatherMessage in $cityName",
                    textAlign: TextAlign.center,
                    style: kMessageTextStyle.copyWith(
                      fontSize: 24.0,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
