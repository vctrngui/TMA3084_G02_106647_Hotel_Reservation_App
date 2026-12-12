import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/room_list_page.dart';
import 'package:hotel_reservation_app/room_type.dart';

Future<void> pumpRooms(
  WidgetTester tester, {
  RoomPreference preferred = RoomPreference.family,
  int guests = 4,
}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: RoomListPage(
        preferred: preferred,
        guests: guests,
        checkIn: '20/11/2026',
      ),
    ),
  );
}

List<ExpansionPanel> panels(WidgetTester tester) {
  return tester
      .widget<ExpansionPanelList>(find.byType(ExpansionPanelList))
      .children;
}

void main() {
  testWidgets('tapping a collapsed header opens that panel', (tester) async {
    await pumpRooms(tester);

    await tester.tap(find.text('Single Room'));
    await tester.pumpAndSettle();

    expect(panels(tester).map((p) => p.isExpanded), [true, false, true]);
  });

  testWidgets('tapping an open header closes that panel', (tester) async {
    await pumpRooms(tester);

    await tester.tap(find.text('Family Room'));
    await tester.pumpAndSettle();

    expect(panels(tester).map((p) => p.isExpanded), [false, false, false]);
  });

  testWidgets('shows warning when guests exceed single room capacity', (
    tester,
  ) async {
    await pumpRooms(tester, preferred: RoomPreference.single, guests: 2);

    expect(find.text('Single Room fits 1 guest'), findsOneWidget);
  });
}