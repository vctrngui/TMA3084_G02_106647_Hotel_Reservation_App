import 'dart:async';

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

class PendingAiService implements AiService {
  PendingAiService(this.response);

  final Future<String> response;

  @override
  Future<String> ask(String prompt) => response;
}

class RetryAiService implements AiService {
  int calls = 0;

  @override
  Future<String> ask(String prompt) async {
    calls++;
    if (calls == 1) throw AiException('Timed out.');
    return 'Here is the answer.';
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
  testWidgets('shows an empty-state hint before asking a question', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: AskPage(service: FakeAiService())),
    );

    expect(find.text('Ask a question to begin.'), findsOneWidget);
  });

  testWidgets('shows progress and disables Ask while waiting', (tester) async {
    final response = Completer<String>();
    await tester.pumpWidget(
      MaterialApp(home: AskPage(service: PendingAiService(response.future))),
    );
    await tester.enterText(find.byType(TextFormField), 'Where can I walk?');
    await tester.tap(find.widgetWithText(FilledButton, 'Ask'));
    await tester.pump();

    expect(find.text('Asking...'), findsOneWidget);
    expect(find.text('Thinking...'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );

    response.complete('Try the lakeside walk.');
    await tester.pumpAndSettle();
    expect(find.text('Try the lakeside walk.'), findsOneWidget);
  });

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
    await ask(
      tester,
      FakeAiService(error: AiException('Timed out.')),
      'Hello there',
    );
    expect(find.text('Timed out.'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('retry sends the question again after an error', (tester) async {
    final service = RetryAiService();
    await ask(tester, service, 'Where can I walk?');
    expect(service.calls, 1);

    await tester.tap(find.text('Try again'));
    await tester.pump();

    expect(find.text('Retrying shortly...'), findsOneWidget);
    expect(service.calls, 1);

    await tester.pump(const Duration(milliseconds: 999));
    expect(service.calls, 1);

    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();

    expect(service.calls, 2);
    expect(find.text('Here is the answer.'), findsOneWidget);
  });

  testWidgets('shows the rate limit message', (tester) async {
    await ask(tester, FakeAiService(error: RateLimitException()), 'Hello');
    expect(find.text('Too many requests. Wait and try again.'), findsOneWidget);
  });

  testWidgets('shows a friendly message for unexpected errors', (tester) async {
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
    expect(
      RateLimitException().message,
      'Too many requests. Wait and try again.',
    );
  });
}
