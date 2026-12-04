import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/ai_service.dart';
import 'package:hotel_reservation_app/ask_page.dart';
import 'package:material_ui/material_ui.dart';

class FakeAiService implements AiService {
  FakeAiService({this.answer = '', this.error});

  final String answer;
  final Object? error;
  String? lastPrompt;

  @override
  Future<String> ask(String prompt) async {
    lastPrompt = prompt;
    if (error != null) throw error!;
    return answer;
  }
}

Future<void> ask(WidgetTester tester, AiService service, String q) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: AskPage(service: service)));
  if (q.isNotEmpty) {
    await tester.enterText(find.byType(TextFormField), q);
  }
  await tester.tap(find.widgetWithText(FilledButton, 'Ask'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the answer from the service', (tester) async {
    final fake = FakeAiService(answer: 'Try the lakeside walk.');
    await ask(tester, fake, 'Where can I walk?');
    expect(find.text('Try the lakeside walk.'), findsOneWidget);
  });

  testWidgets('sends the question inside the prompt', (tester) async {
    final fake = FakeAiService(answer: 'OK');
    await ask(tester, fake, 'Where can I walk?');
    expect(fake.lastPrompt, contains('Where can I walk?'));
  });

  testWidgets('shows a service error message', (tester) async {
    await ask(tester, FakeAiService(error: AiException('Timed out.')),
        'Hello there');
    expect(find.text('Timed out.'), findsOneWidget);
  });

  testWidgets('shows the rate limit message', (tester) async {
    await ask(tester, FakeAiService(error: RateLimitException()), 'Hello');
    expect(find.text('Too many requests. Wait and try again.'),
        findsOneWidget);
  });

  testWidgets('shows a friendly message for unexpected errors',
      (tester) async {
    await ask(tester, FakeAiService(error: StateError('boom')), 'Hello');
    expect(find.text('Something went wrong. Try again.'), findsOneWidget);
  });

  testWidgets('empty question shows a validation error', (tester) async {
    final fake = FakeAiService(answer: 'OK');
    await ask(tester, fake, '');
    expect(find.text('Please type a question'), findsOneWidget);
    expect(fake.lastPrompt, isNull);
  });

  test('AiException prints its message', () {
    expect(AiException('Boom').toString(), 'Boom');
    expect(RateLimitException().message,
        'Too many requests. Wait and try again.');
  });
}
