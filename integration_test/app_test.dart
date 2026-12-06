import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/booking_form_page.dart';
import 'package:hotel_reservation_app/map_page.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

Finder field(String label) => find.widgetWithText(TextFormField, label);

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('empty booking form shows four errors', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: BookingFormPage()));
    await tester.pumpAndSettle();

    await tapVisible(tester, find.text('Reserve'));

    expect(find.text('Please enter your name'), findsOneWidget);
    expect(find.text('Please enter your phone number'), findsOneWidget);
    expect(find.text('Choose a check-in date'), findsOneWidget);
    expect(find.text('Please accept the hotel policy'), findsOneWidget);
  });

  testWidgets('guest books a room and sees the room list', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: BookingFormPage()));
    await tester.pumpAndSettle();

    await tester.enterText(field('Guest name'), 'Ali Hassan');
    await tester.enterText(field('Phone number'), '0123456789');
    await tapVisible(tester, find.text('Choose check-in date'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byType(CheckboxListTile));
    await tapVisible(tester, find.text('Reserve'));

    expect(find.text('Choose Your Room'), findsOneWidget);
  });

  testWidgets('room list opens a room to show its description',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: BookingFormPage()));
    await tester.pumpAndSettle();

    await tester.enterText(field('Guest name'), 'Siti Aminah');
    await tester.enterText(field('Phone number'), '0123456789');
    await tapVisible(tester, find.text('Choose check-in date'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byType(CheckboxListTile));
    await tapVisible(tester, find.text('Reserve'));

    await tester.tap(find.text('Single Room'));
    await tester.pumpAndSettle();

    expect(find.text('One guest, one single bed. RM 120 per night.'),
        findsOneWidget);
  });

  testWidgets('map opens centred on FCSIT with working buttons',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: MapPage(tileUrl: '')));
    await tester.pumpAndSettle();

    expect(find.byTooltip('FCSIT, UNIMAS'), findsOneWidget);

    await tester.tap(find.byTooltip('Zoom in'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Center on FCSIT'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Zoom out'), findsOneWidget);
  });
}
