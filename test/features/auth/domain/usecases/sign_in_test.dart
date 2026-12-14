import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_buddy_ai_starter/core/error/failure.dart';
import 'package:study_buddy_ai_starter/features/auth/domain/entities/app_user.dart';
import 'package:study_buddy_ai_starter/features/auth/domain/repositories/auth_repository.dart';
import 'package:study_buddy_ai_starter/features/auth/domain/usecases/sign_in.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late SignIn signIn;
  const user = AppUser(id: 'uid', email: 'ada@mail.com', displayName: 'Ada');

  setUp(() {
    repository = MockAuthRepository();
    signIn = SignIn(repository);
  });

  test('trims and lowercases the email, then returns the user', () async {
    when(
      () => repository.signIn(email: 'ada@mail.com', password: 'secret1'),
    ).thenAnswer((_) async => user);

    final result = await signIn(email: '  Ada@Mail.com ', password: 'secret1');

    expect(result, user);
    verify(
      () => repository.signIn(email: 'ada@mail.com', password: 'secret1'),
    ).called(1);
  });

  test('rethrows the AuthFailure from the repository', () {
    when(
      () => repository.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenThrow(const AuthFailure('E-mail ou mot de passe incorrect.'));

    expect(
      () => signIn(email: 'ada@mail.com', password: 'wrong1'),
      throwsA(isA<AuthFailure>()),
    );
  });

  test('throws ValidationFailure and never calls the repository', () {
    expect(
      () => signIn(email: 'not-an-email', password: '123'),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(
      () => repository.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    );
  });
}
