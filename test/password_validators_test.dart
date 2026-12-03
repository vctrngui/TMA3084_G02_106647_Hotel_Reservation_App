import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/validators.dart';

void main() {
  group('validatePassword', () {
    test('rejects null and empty', () {
      expect(validatePassword(null), 'Please enter your password');
      expect(validatePassword(''), 'Please enter your password');
    });
    test('rejects fewer than 6 characters', () {
      expect(validatePassword('12345'),
          'Password must have at least 6 characters');
    });
    test('accepts 6 or more characters', () {
      expect(validatePassword('123456'), isNull);
    });
  });

  group('validateConfirmPassword', () {
    test('rejects an empty confirmation', () {
      expect(validateConfirmPassword('secret1', ''),
          'Please confirm your password');
      expect(validateConfirmPassword('secret1', null),
          'Please confirm your password');
    });
    test('rejects a different password', () {
      expect(validateConfirmPassword('secret1', 'secret2'),
          'Passwords do not match');
    });
    test('accepts a matching password', () {
      expect(validateConfirmPassword('secret1', 'secret1'), isNull);
    });
  });
}
