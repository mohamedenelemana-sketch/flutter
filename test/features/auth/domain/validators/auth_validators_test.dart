import 'package:flutter_test/flutter_test.dart';
import 'package:study_buddy_ai_starter/features/auth/domain/validators/auth_validators.dart';

void main() {
  group('AuthValidators.fullName', () {
    test('rejects empty or blank name', () {
      expect(AuthValidators.fullName(null), 'Le nom complet est obligatoire.');
      expect(AuthValidators.fullName('   '), 'Le nom complet est obligatoire.');
    });

    test('rejects a name shorter than 2 or longer than 40 characters', () {
      expect(AuthValidators.fullName('A'), isNotNull);
      expect(AuthValidators.fullName('A' * 41), isNotNull);
    });

    test('accepts a valid name', () {
      expect(AuthValidators.fullName('Ada Lovelace'), isNull);
    });
  });

  group('AuthValidators.email', () {
    test('rejects empty email', () {
      expect(AuthValidators.email(''), "L'e-mail est obligatoire.");
    });

    test('rejects badly formatted emails', () {
      for (final value in [
        'ada',
        'ada@',
        'ada@mail',
        '@mail.com',
        'a b@x.fr',
      ]) {
        expect(
          AuthValidators.email(value),
          "Format d'e-mail invalide.",
          reason: value,
        );
      }
    });

    test('accepts a valid email, even with surrounding spaces', () {
      expect(AuthValidators.email(' ada.l+test@mail.example.com '), isNull);
    });
  });

  group('AuthValidators.password', () {
    test('rejects empty password', () {
      expect(AuthValidators.password(''), 'Le mot de passe est obligatoire.');
    });

    test('rejects passwords shorter than the Firebase minimum (6)', () {
      expect(
        AuthValidators.password('12345'),
        'Le mot de passe doit contenir au moins 6 caractères.',
      );
    });

    test('accepts a 6-character password', () {
      expect(AuthValidators.password('123456'), isNull);
    });
  });
}
