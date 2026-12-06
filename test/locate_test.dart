import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/hotel.dart';
import 'package:hotel_reservation_app/location_service.dart';
import 'package:hotel_reservation_app/map_page.dart';
import 'package:hotel_reservation_app/nearest_hotel.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

const _near = Hotel(
  id: 'near',
  name: 'Near Hotel',
  city: 'Kota Samarahan',
  pricePerNight: 110,
  position: LatLng(1.4635, 110.4262),
);

const _far = Hotel(
  id: 'far',
  name: 'Far Hotel',
  city: 'Kota Samarahan',
  pricePerNight: 90,
  position: LatLng(1.4720, 110.4245),
);

const _user = LatLng(1.4636, 110.4263);

class FakeLocation implements LocationService {
  FakeLocation(this.result);

  final LocationResult result;

  @override
  Future<LocationResult> locate() async => result;
}

Future<void> pumpMap(
  WidgetTester tester,
  LocationResult result, {
  List<Hotel> hotels = const [_near, _far],
}) async {
  await tester.pumpWidget(MaterialApp(
    home: MapPage(
      tileUrl: '',
      hotels: Stream.value(hotels),
      location: FakeLocation(result),
    ),
  ));
  await tester.pump();
}

Future<void> tapLocate(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Locate me'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  group('findNearest', () {
    test('picks the closest hotel', () {
      final result = findNearest(_user, const [_far, _near]);
      expect(result!.hotel.id, 'near');
      expect(result.meters, lessThan(100));
    });

    test('returns null when there are no hotels', () {
      expect(findNearest(_user, const []), isNull);
    });

    test('shows short distances in metres', () {
      expect(NearestHotel(_near, 250.4).distanceText, '250 m');
    });

    test('shows long distances in kilometres', () {
      expect(NearestHotel(_near, 1234).distanceText, '1.2 km');
    });
  });

  group('Locate me', () {
    testWidgets('shows the nearest hotel and a marker for you',
        (tester) async {
      await pumpMap(tester, const LocationResult.ok(_user));
      await tapLocate(tester);

      expect(find.textContaining('Nearest hotel: Near Hotel'), findsOneWidget);
      expect(find.byTooltip('You are here'), findsOneWidget);
    });

    testWidgets('shows a message when permission is denied', (tester) async {
      await pumpMap(
          tester, const LocationResult.failed(LocationStatus.denied));
      await tapLocate(tester);

      expect(
        find.text(
            'Location permission denied. Allow location to find the nearest hotel.'),
        findsOneWidget,
      );
    });

    testWidgets('shows a message when permission is blocked', (tester) async {
      await pumpMap(
          tester, const LocationResult.failed(LocationStatus.deniedForever));
      await tapLocate(tester);

      expect(
        find.text(
            'Location permission is blocked. Turn it on in the app settings.'),
        findsOneWidget,
      );
    });

    testWidgets('shows a message when location is turned off',
        (tester) async {
      await pumpMap(
          tester, const LocationResult.failed(LocationStatus.serviceDisabled));
      await tapLocate(tester);

      expect(
        find.text(
            'Location is turned off. Turn it on to find the nearest hotel.'),
        findsOneWidget,
      );
    });

    testWidgets('shows a message when the location fails', (tester) async {
      await pumpMap(
          tester, const LocationResult.failed(LocationStatus.failed));
      await tapLocate(tester);

      expect(find.text('Could not get your location. Try again.'),
          findsOneWidget);
    });

    testWidgets('says so when there are no hotels', (tester) async {
      await pumpMap(tester, const LocationResult.ok(_user), hotels: const []);
      await tapLocate(tester);

      expect(find.text('No hotels to compare yet.'), findsOneWidget);
    });

    testWidgets('has no Locate me button without a location service',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: MapPage(tileUrl: '')));

      expect(find.byTooltip('Locate me'), findsNothing);
    });
  });
}
