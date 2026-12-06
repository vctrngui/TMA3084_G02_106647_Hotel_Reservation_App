import 'package:latlong2/latlong.dart';
import 'hotel.dart';

class NearestHotel {
  const NearestHotel(this.hotel, this.meters);

  final Hotel hotel;
  final double meters;

  String get distanceText => meters < 1000
      ? '${meters.round()} m'
      : '${(meters / 1000).toStringAsFixed(1)} km';
}

/// The hotel closest to [from], or null when there are no hotels.
NearestHotel? findNearest(LatLng from, List<Hotel> hotels) {
  const distance = Distance();
  NearestHotel? best;
  for (final hotel in hotels) {
    final meters = distance.as(LengthUnit.Meter, from, hotel.position);
    if (best == null || meters < best.meters) {
      best = NearestHotel(hotel, meters);
    }
  }
  return best;
}
