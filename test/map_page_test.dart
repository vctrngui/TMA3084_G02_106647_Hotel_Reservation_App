import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/map_page.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shows the three map buttons with tooltips', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: MapPage(tileUrl: '')));

    expect(find.byTooltip('Zoom in'), findsOneWidget);
    expect(find.byTooltip('Zoom out'), findsOneWidget);
    expect(find.byTooltip('Center on FCSIT'), findsOneWidget);
  });

  testWidgets('shows a note when there is no map key', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: MapPage(tileUrl: '')));

    expect(find.textContaining('Map tiles are off'), findsOneWidget);
  });

  testWidgets('map buttons can be tapped', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: MapPage(tileUrl: '')));

    await tester.tap(find.byTooltip('Zoom in'));
    await tester.pump();
    await tester.tap(find.byTooltip('Zoom out'));
    await tester.pump();
    await tester.tap(find.byTooltip('Center on FCSIT'));
    await tester.pump();

    expect(find.byTooltip('Zoom in'), findsOneWidget);
  });
}
