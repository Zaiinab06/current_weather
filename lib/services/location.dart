import 'package:geolocator/geolocator.dart';

class Location {
  double? latitude;
  double? longitude;

  // Ab yeh method String return karega agar koi error hua
  Future<String?> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // 1. Check karein agar GPS device se turned off hai
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return 'Please turn on your location services/GPS.';
    }

    // 2. Check karein agar permission denied hai
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return 'Location permissions are denied.';
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return 'Location permissions are permanently denied. Please enable them from settings.';
    }

    try {
      LocationSettings locationSettings = const LocationSettings(
        accuracy: LocationAccuracy.low,
        distanceFilter: 100,
      );

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: locationSettings,
      );

      latitude = position.latitude;
      longitude = position.longitude;
      print(position);
      return null; // Koi error nahi hai
    } catch (e) {
      print(e);
      return 'Something went wrong while fetching location.';
    }
  }
}
