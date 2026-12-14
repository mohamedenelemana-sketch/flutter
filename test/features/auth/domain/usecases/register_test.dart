import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_buddy_ai_starter/core/error/failure.dart';
import 'package:study_buddy_ai_starter/features/auth/domain/entities/app_user.dart';
import 'package:study_buddy_ai_starter/features/auth/domain/repositories/auth_repository.dart';
import 'package:study_buddy_ai_starter/features/auth/domain/usecases/register.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late Register register;
  const user = AppUser(id: 'uid', email: 'ada@mail.com', displayName: 'Ada L');

  setUp(() {
    repository = MockAuthRepository();
    register = Register(repository);
  });

  test('trims the name, normalizes the email and returns the user', () async {
    when(
      () => repository.register(
        fullName: 'Ada L',
        email: 'ada@mail.com',
        password: 'secret1',
      ),
    ).thenAnswer((_) async => user);

    final result = await register(
      fullName: ' Ada L ',
      email: 'ADA@mail.com ',
      password: 'secret1',
    );

    expect(result, user);
  });

  test('rethrows the AuthFailure from the repository', () {
    when(
      () => repository.register(
        fullName: any(named: 'fullName'),
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenThrow(const AuthFailure('Cette adresse e-mail est déjà utilisée.'));

    expect(
      () => register(
        fullName: 'Ada L',
        email: 'ada@mail.com',
        password: 'secret1',
      ),
      throwsA(isA<AuthFailure>()),
    );
  });

  test('throws ValidationFailure on an empty name without network call', () {
    expect(
      () => register(fullName: '', email: 'ada@mail.com', password: 'secret1'),
      throwsA(isA<ValidationFailure>()),
    );
    verifyZeroInteractions(repository);
  });
}
