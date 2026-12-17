import 'package:connectme_app/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('full name', () {
    test('rejects an empty name', () {
      expect(Validators.fullName(''), isNotNull);
    });

    test('rejects a lower case first letter', () {
      expect(
        Validators.fullName('amr'),
        'Start the name with a capital letter',
      );
    });

    test('accepts a capitalised name', () {
      expect(Validators.fullName('Amr Elsherif'), isNull);
    });
  });

  group('email', () {
    test('rejects a value without @', () {
      expect(Validators.email('amr.example.com'), isNotNull);
    });

    test('rejects an @ at the edge', () {
      expect(Validators.email('@example.com'), isNotNull);
      expect(Validators.email('amr@'), isNotNull);
    });

    test('accepts a normal address', () {
      expect(Validators.email('amr@example.com'), isNull);
    });
  });

  group('password', () {
    test('rejects fewer than six characters', () {
      expect(Validators.password('12345'), 'Use at least 6 characters');
    });

    test('accepts six characters', () {
      expect(Validators.password('123456'), isNull);
    });

    test('rejects a mismatched confirmation', () {
      expect(Validators.confirmPassword('1234567', '123456'), isNotNull);
    });

    test('accepts a matching confirmation', () {
      expect(Validators.confirmPassword('123456', '123456'), isNull);
    });
  });

  group('post content', () {
    test('rejects blank text', () {
      expect(Validators.postContent('   '), isNotNull);
    });

    test('rejects more than 500 characters', () {
      expect(Validators.postContent('a' * 501), isNotNull);
    });

    test('accepts a normal post', () {
      expect(Validators.postContent('Hello community'), isNull);
    });
  });
}
