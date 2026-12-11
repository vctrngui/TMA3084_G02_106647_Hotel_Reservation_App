import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/hotel.dart';
import 'package:hotel_reservation_app/map_config.dart';
import 'package:hotel_reservation_app/map_page.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

const _hotel = Hotel(
  id: 'h1',
  name: 'Test Hotel',
  city: 'Kota Samarahan',
  pricePerNight: 120,
  position: LatLng(1.4690, 110.4295),
);

const _noPriceHotel = Hotel(
  id: 'h2',
  name: 'Test Hotel',
  city: 'Kota Samarahan',
  pricePerNight: 0,
  position: LatLng(1.4690, 110.4295),
);

void main() {
  testWidgets('shows the map controls with tooltips', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: MapPage(tileUrl: '')));

    expect(find.byTooltip('Zoom in'), findsOneWidget);
    expect(find.byTooltip('Zoom out'), findsOneWidget);
    expect(find.byTooltip('Rotate map'), findsOneWidget);
    expect(find.byTooltip('Center on FCSIT'), findsOneWidget);
  });

  test('uses OpenStreetMap tiles without an API key', () {
    expect(kTileUrl, 'https://tile.openstreetmap.org/{z}/{x}/{y}.png');
  });

  testWidgets('shows OpenStreetMap attribution', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: MapPage(tileUrl: '')));

    expect(find.text('© OpenStreetMap contributors'), findsOneWidget);
  });

  testWidgets('map buttons can be tapped', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: MapPage(tileUrl: '')));

    await tester.tap(find.byTooltip('Zoom in'));
    await tester.pump();
    await tester.tap(find.byTooltip('Zoom out'));
    await tester.pump();
    await tester.tap(find.byTooltip('Rotate map'));
    await tester.pump();
    await tester.tap(find.byTooltip('Center on FCSIT'));
    await tester.pump();

    expect(find.byTooltip('Zoom in'), findsOneWidget);
  });

  testWidgets('draws a marker for each hotel', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MapPage(tileUrl: '', hotels: Stream.value(const [_hotel])),
      ),
    );
    await tester.pump();

    expect(find.byTooltip('Test Hotel'), findsOneWidget);
  });

  testWidgets('tapping a hotel marker shows its name and price', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MapPage(tileUrl: '', hotels: Stream.value(const [_hotel])),
      ),
    );
    await tester.pump();

    await tester.tap(find.byTooltip('Test Hotel'));
    await tester.pump();

    expect(find.text('Test Hotel, RM 120 per night'), findsOneWidget);
  });

  testWidgets('tapping a hotel with no price says price not available', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MapPage(tileUrl: '', hotels: Stream.value(const [_noPriceHotel])),
      ),
    );
    await tester.pump();

    await tester.tap(find.byTooltip('Test Hotel'));
    await tester.pump();

    expect(find.text('Test Hotel, price not available'), findsOneWidget);
    expect(find.textContaining('RM 0'), findsNothing);
  });
}
