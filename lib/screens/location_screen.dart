import 'dart:ui';
import 'package:current_weather/utilities/constant.dart';
import 'package:current_weather/screens/city_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; // Riverpod integration
import 'package:current_weather/services/weather_provider.dart'; // Provider import
import 'package:current_weather/models/weather_model.dart';
import 'package:current_weather/services/weather.dart';
import 'package:geolocator/geolocator.dart';
import 'package:lottie/lottie.dart';

class LocationScreen extends ConsumerStatefulWidget {
  final WeatherData? loctionWeather;

  const LocationScreen({super.key, this.loctionWeather});

  @override
  ConsumerState<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends ConsumerState<LocationScreen>
    with WidgetsBindingObserver {
  final WeatherModel weatherModelHelper = WeatherModel();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(weatherProvider.notifier).fetchCurrentLocationWeather();
    }
  }

  Future<void> _navigateToCityScreen(BuildContext context) async {
    var typedName = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => CityScreen()),
    );
    if (typedName != null && typedName.toString().isNotEmpty) {
      ref.read(weatherProvider.notifier).fetchCityWeather(typedName.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final weatherAsync = ref.watch(weatherProvider);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: const AssetImage('images/bg4.jpg'),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.55),
              BlendMode.darken,
            ),
          ),
        ),
        constraints: const BoxConstraints.expand(),
        child: SafeArea(
          child: weatherAsync.when(
            loading: () => const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
            error: (err, stack) => Center(
              child: Text(
                'Error: ${err.toString()}',
                style: kMessageTextStyle.copyWith(fontSize: 24.0),
              ),
            ),
            data: (weatherData) {
              if (weatherData == null) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Container(
                      padding: const EdgeInsets.all(24.0),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(24.0),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.25),
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.location_off,
                            color: Colors.blue[200],
                            size: 60.0,
                          ),
                          const SizedBox(height: 16.0),
                          Text(
                            'City Not Found!',
                            style: kMessageTextStyle.copyWith(
                              fontSize: 24.0,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8.0),
                          const Text(
                            'The city name you entered doesn\'t exist. Please try again with a valid name.',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14.0,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24.0),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blueAccent.shade700,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20.0,
                                    vertical: 12.0,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12.0),
                                  ),
                                ),
                                onPressed: () => _navigateToCityScreen(context),
                                icon: const Icon(
                                  Icons.search,
                                  color: Colors.white,
                                ),
                                label: const Text(
                                  'Try Again',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12.0),

                              OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(
                                    color: Colors.white.withOpacity(0.5),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16.0,
                                    vertical: 12.0,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12.0),
                                  ),
                                ),
                                onPressed: () {
                                  ref
                                      .read(weatherProvider.notifier)
                                      .fetchCurrentLocationWeather();
                                },
                                icon: const Icon(
                                  Icons.my_location,
                                  color: Colors.white,
                                ),
                                label: const Text(
                                  'My Location',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              final int temp = weatherData.temperature;
              final String conditionIcon = weatherModelHelper.getWeatherIcon(
                weatherData.conditionCode,
              );
              final String message = weatherModelHelper.getMessage(temp);
              final String cityName = weatherData.cityName;

              bool isLocationOff = weatherData.conditionCode == 999;

              return Stack(
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10.0,
                          vertical: 5.0,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            TextButton(
                              onPressed: () {
                                ref
                                    .read(weatherProvider.notifier)
                                    .fetchCurrentLocationWeather();
                              },
                              child: const Icon(
                                Icons.near_me,
                                size: 50.0,
                                color: Colors.white,
                              ),
                            ),
                            TextButton(
                              onPressed: () => _navigateToCityScreen(context),
                              child: const Icon(
                                Icons.location_city,
                                size: 50.0,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.only(
                          left: 35.0,
                          top: 15.0,
                          right: 35.0,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  '$temp°',
                                  style: kTempTextStyle.copyWith(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 65.0,
                                  ),
                                ),
                                const SizedBox(width: 20.0),
                                weatherData.conditionCode == 999
                                    ? Text(
                                        conditionIcon,
                                        style: const TextStyle(fontSize: 45.0),
                                      )
                                    : SizedBox(
                                        width: 85.0,
                                        height: 85.0,
                                        child: Lottie.asset(
                                          weatherModelHelper.getLottieAnimation(
                                            weatherData.conditionCode,
                                          ),
                                          fit: BoxFit.contain,
                                        ),
                                      ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const Spacer(),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Container(
                                margin: const EdgeInsets.only(right: 8.0),
                                padding: const EdgeInsets.all(16.0),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(20.0),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.25),
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.water_drop,
                                      color: Colors.blue[200],
                                      size: 28,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '${weatherData.humidity}%',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const Text(
                                      'Humidity',
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Expanded(
                              child: Container(
                                margin: const EdgeInsets.only(right: 8.0),
                                padding: const EdgeInsets.all(16.0),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(20.0),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.25),
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.air,
                                      color: Colors.green[200],
                                      size: 28,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      weatherData.windSpeed.toStringAsFixed(1),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const Text(
                                      'Wind m/s',
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(16.0),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(20.0),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.25),
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.umbrella,
                                      color: Colors.purple[200],
                                      size: 28,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '${weatherData.precipitation.toStringAsFixed(1)}mm',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const Text(
                                      'Rain',
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      Padding(
                        padding: const EdgeInsets.only(
                          left: 24.0,
                          right: 24.0,
                          bottom: 40.0,
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(20.0),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(24.0),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.25),
                            ),
                          ),
                          child: Text(
                            temp == 0 &&
                                    (conditionIcon == '📍' ||
                                        conditionIcon == '❌')
                                ? weatherData.cityName
                                : "$message in $cityName",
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

                  if (isLocationOff)
                    Positioned.fill(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 8.0, sigmaY: 8.0),
                        child: Container(
                          color: Colors.black.withOpacity(0.5),
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 30.0,
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(24.0),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(24.0),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.3),
                                  ),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.location_off,
                                      color: Colors.blue[300],
                                      size: 60.0,
                                    ),
                                    const SizedBox(height: 16.0),
                                    Text(
                                      'Location Services Off',
                                      style: kMessageTextStyle.copyWith(
                                        fontSize: 22.0,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 10.0),
                                    Text(
                                      weatherData.cityName,
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 14.0,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 24.0),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            Colors.blueAccent.shade700,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            12.0,
                                          ),
                                          side: BorderSide(
                                            color: Colors.blue[300]!
                                                .withOpacity(0.5),
                                          ),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 32.0,
                                          vertical: 12.0,
                                        ),
                                        elevation: 5,
                                      ),
                                      onPressed: () async {
                                        await Geolocator.openLocationSettings();
                                      },
                                      child: const Text(
                                        'Turn On Location',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 16.0,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
