import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

enum LocationStatus { ok, denied, deniedForever, serviceDisabled, failed }

class LocationResult {
  const LocationResult.ok(LatLng this.position) : status = LocationStatus.ok;
  const LocationResult.failed(this.status) : position = null;

  final LocationStatus status;
  final LatLng? position;
}

abstract class LocationService {
  Future<LocationResult> locate();
}

class GeolocatorService implements LocationService {
  @override
  Future<LocationResult> locate() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const LocationResult.failed(LocationStatus.serviceDisabled);
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        return const LocationResult.failed(LocationStatus.deniedForever);
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.unableToDetermine) {
        return const LocationResult.failed(LocationStatus.denied);
      }
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return LocationResult.ok(LatLng(p.latitude, p.longitude));
    } catch (_) {
      return const LocationResult.failed(LocationStatus.failed);
    }
  }
}
