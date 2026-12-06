import 'package:latlong2/latlong.dart';

class Hotel {
  const Hotel({
    required this.id,
    required this.name,
    required this.city,
    required this.pricePerNight,
    required this.position,
  });

  final String id;
  final String name;
  final String city;
  final num pricePerNight;
  final LatLng position;

  /// Returns null when latitude or longitude is missing or out of range.
  static Hotel? fromMap(String id, Map<String, dynamic> data) {
    final lat = data['latitude'];
    final lng = data['longitude'];
    if (lat is! num || lng is! num) return null;
    if (lat < -90 || lat > 90 || lng < -180 || lng > 180) return null;
    return Hotel(
      id: id,
      name: (data['name'] as String?) ?? 'Hotel',
      city: (data['city'] as String?) ?? '',
      pricePerNight: (data['price_per_night'] as num?) ?? 0,
      position: LatLng(lat.toDouble(), lng.toDouble()),
    );
  }
}
