import 'package:geolocator/geolocator.dart';

enum LocationProblem { serviceDisabled, denied, deniedForever, unavailable }

class LocationException implements Exception {
  final LocationProblem problem;
  const LocationException(this.problem);

  String get message {
    switch (problem) {
      case LocationProblem.serviceDisabled:
        return 'Location services are turned off. Turn them on and try again.';
      case LocationProblem.denied:
        return 'Location permission was denied. Prayer times need your location.';
      case LocationProblem.deniedForever:
        return 'Location permission is blocked. Enable it for this app in system settings.';
      case LocationProblem.unavailable:
        return 'Could not get your location. Try again.';
    }
  }

  @override
  String toString() => 'LocationException($problem)';
}

/// Resolves the current position. "While in use" and "always" both work.
/// Throws [LocationException] with a reason the UI can show.
class ServicesLocation {
  Future<Position> getPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationException(LocationProblem.serviceDisabled);
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    switch (permission) {
      case LocationPermission.denied:
        throw const LocationException(LocationProblem.denied);
      case LocationPermission.deniedForever:
        throw const LocationException(LocationProblem.deniedForever);
      case LocationPermission.whileInUse:
      case LocationPermission.always:
      case LocationPermission.unableToDetermine:
        break;
    }
    try {
      return await Geolocator.getCurrentPosition();
    } catch (_) {
      throw const LocationException(LocationProblem.unavailable);
    }
  }
}
