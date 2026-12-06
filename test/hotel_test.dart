import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/hotel.dart';

void main() {
  test('reads a valid hotel document', () {
    final hotel = Hotel.fromMap('a1', {
      'name': 'Campus View Inn',
      'city': 'Kota Samarahan',
      'price_per_night': 110,
      'latitude': 1.4635,
      'longitude': 110.4262,
    });
    expect(hotel, isNotNull);
    expect(hotel!.name, 'Campus View Inn');
    expect(hotel.position.latitude, 1.4635);
    expect(hotel.position.longitude, 110.4262);
    expect(hotel.pricePerNight, 110);
  });

  test('skips a hotel with no latitude or longitude', () {
    expect(Hotel.fromMap('a2', {'name': 'No coords'}), isNull);
    expect(Hotel.fromMap('a3', {'latitude': 1.4}), isNull);
  });

  test('skips a hotel with coordinates out of range', () {
    expect(Hotel.fromMap('a4', {'latitude': 95, 'longitude': 110}), isNull);
    expect(Hotel.fromMap('a5', {'latitude': 1, 'longitude': 200}), isNull);
  });

  test('skips a hotel whose coordinates are text', () {
    expect(
        Hotel.fromMap('a6', {'latitude': '1.4', 'longitude': '110.4'}), isNull);
  });

  test('uses defaults when name and price are missing', () {
    final hotel = Hotel.fromMap('a7', {'latitude': 1.4, 'longitude': 110.4});
    expect(hotel!.name, 'Hotel');
    expect(hotel.pricePerNight, 0);
  });
}
