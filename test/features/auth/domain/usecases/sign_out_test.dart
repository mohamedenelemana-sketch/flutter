import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_buddy_ai_starter/core/error/failure.dart';
import 'package:study_buddy_ai_starter/features/auth/domain/repositories/auth_repository.dart';
import 'package:study_buddy_ai_starter/features/auth/domain/usecases/sign_out.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late SignOut signOut;

  setUp(() {
    repository = MockAuthRepository();
    signOut = SignOut(repository);
  });

  test('delegates to the repository', () async {
    when(() => repository.signOut()).thenAnswer((_) async {});

    await signOut();

    verify(() => repository.signOut()).called(1);
  });

  test('rethrows the failure from the repository', () {
    when(
      () => repository.signOut(),
    ).thenThrow(const NetworkFailure('Pas de connexion Internet. Réessayez.'));

    expect(() => signOut(), throwsA(isA<NetworkFailure>()));
  });
}
