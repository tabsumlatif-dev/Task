import 'package:flutter_test/flutter_test.dart';
import 'package:tabassum_task/core/validators/validators.dart';
import 'package:tabassum_task/core/errors/exceptions.dart';

void main() {
  group('Validators', () {
    group('validateUsername', () {
      test('should return username when valid', () {
        expect(Validators.validateUsername('validuser'), 'validuser');
        expect(Validators.validateUsername('user123'), 'user123');
      });

      test('should throw ValidationException when empty', () {
        expect(
          () => Validators.validateUsername(''),
          throwsA(isA<ValidationException>()),
        );
        expect(
          () => Validators.validateUsername(null),
          throwsA(isA<ValidationException>()),
        );
      });

      test('should throw ValidationException when less than 3 characters', () {
        expect(
          () => Validators.validateUsername('ab'),
          throwsA(isA<ValidationException>()),
        );
        expect(
          () => Validators.validateUsername('a'),
          throwsA(isA<ValidationException>()),
        );
      });
    });

    group('validatePassword', () {
      test('should return password when valid', () {
        expect(Validators.validatePassword('password123'), 'password123');
        expect(Validators.validatePassword('validpass'), 'validpass');
      });

      test('should throw ValidationException when empty', () {
        expect(
          () => Validators.validatePassword(''),
          throwsA(isA<ValidationException>()),
        );
        expect(
          () => Validators.validatePassword(null),
          throwsA(isA<ValidationException>()),
        );
      });

      test('should throw ValidationException when less than 6 characters', () {
        expect(
          () => Validators.validatePassword('12345'),
          throwsA(isA<ValidationException>()),
        );
        expect(
          () => Validators.validatePassword('pass'),
          throwsA(isA<ValidationException>()),
        );
      });
    });

    group('validateTodoTitle', () {
      test('should return title when valid', () {
        expect(Validators.validateTodoTitle('Valid task title'), 'Valid task title');
        expect(Validators.validateTodoTitle('Task'), 'Task');
      });

      test('should throw ValidationException when empty', () {
        expect(
          () => Validators.validateTodoTitle(''),
          throwsA(isA<ValidationException>()),
        );
        expect(
          () => Validators.validateTodoTitle(null),
          throwsA(isA<ValidationException>()),
        );
      });

      test('should throw ValidationException when more than 200 characters', () {
        final longTitle = 'a' * 201;
        expect(
          () => Validators.validateTodoTitle(longTitle),
          throwsA(isA<ValidationException>()),
        );
      });
    });

    group('safeValidate', () {
      test('should return value when validation succeeds', () {
        expect(
          Validators.safeValidate(() => Validators.validateUsername('validuser')),
          'validuser',
        );
      });

      test('should return null when validation fails', () {
        expect(
          Validators.safeValidate(() => Validators.validateUsername('')),
          isNull,
        );
      });
    });
  });
}
