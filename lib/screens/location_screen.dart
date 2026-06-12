import 'package:current_weather/utilities/constant.dart';
import 'package:current_weather/screens/city_screen.dart';
import 'package:flutter/material.dart';
import 'package:current_weather/services/weather.dart';
import 'package:current_weather/models/weather_model.dart';
import 'package:lottie/lottie.dart'; // Lottie package import kiya

class LocationScreen extends StatefulWidget {
  final WeatherData?
  loctionWeather; // Loading screen ke spelling se match rakha hai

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
    updateUI(widget.loctionWeather); // Initial data load
  }

  void updateUI(WeatherData? weatherData) {
    setState(() {
      if (weatherData == null) {
        temperature = 0;
        weatherIcon = '❌';
        weatherMessage = 'Unable to get data';
        cityName = 'Unknown';
        return;
      }

      // AGAR LOCATION OFF YA PERMISSION DENIED HUI TO YEH CHALEGA
      if (weatherData.conditionCode == 999) {
        temperature = 0;
        weatherIcon = '📍';
        weatherMessage =
            weatherData.cityName; // Is mein hamara custom error text hoga
        cityName = 'Device';
        return;
      }

      // Normal execution agar data sahi salaamat mil jaye
      temperature = weatherData.temperature;
      cityName = weatherData.cityName;
      weatherIcon = weather.getWeatherIcon(weatherData.conditionCode);
      weatherMessage = weather.getMessage(temperature);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset:
          false, // Keyboard khulne par UI kharab nahi hoga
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
                      onPressed: () async {
                        // Current Location Refresh
                        var weatherData = await weather.getLocationWeather();
                        updateUI(weatherData);
                      },
                      child: Icon(
                        Icons.near_me,
                        size: 50.0,
                        color: Colors.white,
                      ),
                    ),
                    TextButton(
                      onPressed: () async {
                        // City Screen par jana aur text wapas lena
                        var typedName = await Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => CityScreen()),
                        );
                        if (typedName != null &&
                            typedName.toString().isNotEmpty) {
                          var weatherData = await weather.getCityWeather(
                            typedName,
                          );
                          updateUI(weatherData);
                        }
                      },
                      child: Icon(
                        Icons.location_city,
                        size: 50.0,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),

              // 2. Temperature and Animated Weather Icon
              Padding(
                padding: EdgeInsets.only(left: 35.0, top: 15.0, right: 35.0),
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
                            fontSize: 65.0,
                          ),
                        ),
                        SizedBox(width: 20.0),
                        // CONDITION CHECK: Agar data fail hua to icon, agar sahi chala to Lottie Animation!
                        weatherIcon == '❌' || weatherIcon == '📍'
                            ? Text(
                                weatherIcon,
                                style: TextStyle(fontSize: 45.0),
                              )
                            : SizedBox(
                                width:
                                    85.0, // Animation ka size control karne ke liye
                                height: 85.0,
                                child: Lottie.asset(
                                  'assets/sunnyday.json',
                                  fit: BoxFit.contain,
                                ),
                              ),
                      ],
                    ),
                  ],
                ),
              ),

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
                    temperature == 0 &&
                            (weatherIcon == '📍' || weatherIcon == '❌')
                        ? weatherMessage
                        : "$weatherMessage in $cityName",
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
