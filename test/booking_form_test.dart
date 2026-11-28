import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Replace with your actual package import, e.g.:
// import 'package:your_app/booking_form_page.dart';

/// Placeholder widget so this test file is self-contained until wired to
/// `lib/booking_form_page.dart`. Remove this and import `BookingFormPage`.
class BookingFormPage extends StatefulWidget {
  const BookingFormPage({super.key});

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  DateTime? _checkInDate;
  bool _policyAccepted = false;
  String? _policyError;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _onReserve() {
    final validForm = _formKey.currentState?.validate() ?? false;
    setState(() {
      _policyError = _policyAccepted ? null : 'Please accept the policy';
    });

    if (validForm && _policyAccepted && _checkInDate != null) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(
            body: Center(child: Text('Choose Your Room')),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Booking Form')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              key: const Key('name_field'),
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Name'),
              onChanged: (_) {
                if (_nameController.text.trim().length >= 3) {
                  _formKey.currentState?.validate();
                }
              },
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) {
                  return 'Name is required';
                }
                if (text.length < 3) {
                  return 'Name must have at least 3 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('phone_field'),
              controller: _phoneController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Phone'),
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) {
                  return 'Phone is required';
                }
                if (!RegExp(r'^\d{10,11}$').hasMatch(text)) {
                  return 'Use 10 or 11 digits, numbers only';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            ListTile(
              key: const Key('checkin_date_field'),
              title: Text(
                _checkInDate == null
                    ? 'Check-in date'
                    : _checkInDate!.toIso8601String().split('T').first,
              ),
              subtitle: _checkInDate == null
                  ? const Text(
                      'Check-in date is required',
                      style: TextStyle(color: Colors.red),
                    )
                  : null,
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: DateTime(2026, 12, 1),
                  firstDate: DateTime(2026, 1, 1),
                  lastDate: DateTime(2027, 12, 31),
                );
                if (picked != null) {
                  setState(() => _checkInDate = picked);
                }
              },
            ),
            CheckboxListTile(
              key: const Key('policy_checkbox'),
              value: _policyAccepted,
              title: const Text('I accept the booking policy'),
              subtitle: _policyError != null
                  ? Text(
                      _policyError!,
                      style: const TextStyle(color: Colors.red),
                    )
                  : null,
              onChanged: (val) {
                setState(() {
                  _policyAccepted = val ?? false;
                  if (_policyAccepted) {
                    _policyError = null;
                  }
                });
              },
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _onReserve,
              child: const Text('Reserve'),
            ),
          ],
        ),
      ),
    );
  }
}

void main() {
  Future<void> pumpBookingForm(WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: BookingFormPage(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'AC1 shows errors for name, phone, check-in date, and policy when tapping Reserve with empty fields',
    (WidgetTester tester) async {
      await pumpBookingForm(tester);

      await tester.tap(find.text('Reserve'));
      await tester.pumpAndSettle();

      expect(find.text('Name is required'), findsOneWidget);
      expect(find.text('Phone is required'), findsOneWidget);
      expect(find.text('Check-in date is required'), findsOneWidget);
      expect(find.text('Please accept the policy'), findsOneWidget);
    },
  );

  testWidgets(
    'AC2 shows "Use 10 or 11 digits, numbers only" when phone has fewer than 10 digits and Reserve is tapped',
    (WidgetTester tester) async {
      await pumpBookingForm(tester);

      final phoneField = find.byKey(const Key('phone_field'));
      await tester.enterText(phoneField, '012345678');
      await tester.tap(find.text('Reserve'));
      await tester.pumpAndSettle();

      expect(find.text('Use 10 or 11 digits, numbers only'), findsOneWidget);
    },
  );

  testWidgets(
    'AC3 shows "Name must have at least 3 characters" when name has fewer than 3 characters and Reserve is tapped',
    (WidgetTester tester) async {
      await pumpBookingForm(tester);

      final nameField = find.byKey(const Key('name_field'));
      await tester.enterText(nameField, 'Al');
      await tester.tap(find.text('Reserve'));
      await tester.pumpAndSettle();

      expect(find.text('Name must have at least 3 characters'), findsOneWidget);
    },
  );

  testWidgets(
    'AC4 opens Choose Your Room screen when name, phone, check-in date, and policy are valid and Reserve is tapped',
    (WidgetTester tester) async {
      await pumpBookingForm(tester);

      await tester.enterText(find.byKey(const Key('name_field')), 'Amina Tan');
      await tester.enterText(find.byKey(const Key('phone_field')), '0123456789');

      // Select a check-in date via the date picker dialog.
      await tester.tap(find.byKey(const Key('checkin_date_field')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      // Accept policy.
      await tester.tap(find.byKey(const Key('policy_checkbox')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Reserve'));
      await tester.pumpAndSettle();

      expect(find.text('Choose Your Room'), findsOneWidget);
    },
  );

  testWidgets(
    'AC5 removes name field error when a valid name is entered after an error appeared',
    (WidgetTester tester) async {
      await pumpBookingForm(tester);

      final nameField = find.byKey(const Key('name_field'));

      // Trigger error under name field.
      await tester.enterText(nameField, 'A');
      await tester.tap(find.text('Reserve'));
      await tester.pumpAndSettle();
      expect(find.text('Name must have at least 3 characters'), findsOneWidget);

      // Enter a valid name and verify the error disappears.
      await tester.enterText(nameField, 'Amina');
      await tester.pumpAndSettle();
      expect(find.text('Name must have at least 3 characters'), findsNothing);
      expect(find.text('Name is required'), findsNothing);
    },
  );
}