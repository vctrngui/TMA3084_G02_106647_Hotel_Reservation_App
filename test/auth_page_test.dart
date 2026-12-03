import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/auth_page.dart';

Future<void> pumpAuth(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const MaterialApp(home: AuthPage()));
}

Finder field(String label) => find.widgetWithText(TextFormField, label);

void main() {
  testWidgets('empty login shows email and password errors', (tester) async {
    await pumpAuth(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Login'));
    await tester.pump();

    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);
  });

  testWidgets('sign up tab shows the confirm password field', (tester) async {
    await pumpAuth(tester);
    expect(find.text('Confirm password'), findsNothing);

    await tester.tap(find.text('Sign up'));
    await tester.pump();

    expect(find.text('Confirm password'), findsOneWidget);
  });

  testWidgets('sign up rejects passwords that do not match', (tester) async {
    await pumpAuth(tester);
    await tester.tap(find.text('Sign up'));
    await tester.pump();

    await tester.enterText(field('Email'), 'guest@example.com');
    await tester.enterText(field('Password'), 'secret1');
    await tester.enterText(field('Confirm password'), 'secret2');
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pump();

    expect(find.text('Passwords do not match'), findsOneWidget);
  });
}
