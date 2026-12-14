import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_buddy_ai_starter/core/error/failure.dart';
import 'package:study_buddy_ai_starter/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:study_buddy_ai_starter/features/auth/domain/entities/app_user.dart';

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockUserCredential extends Mock implements UserCredential {}

class MockUser extends Mock implements User {}

void main() {
  late MockFirebaseAuth auth;
  late AuthRepositoryImpl repository;
  late MockUser user;
  late MockUserCredential credential;

  setUp(() {
    auth = MockFirebaseAuth();
    repository = AuthRepositoryImpl(auth);
    user = MockUser();
    credential = MockUserCredential();
    when(() => user.uid).thenReturn('uid');
    when(() => user.email).thenReturn('ada@mail.com');
    when(() => user.displayName).thenReturn('Ada L');
    when(() => credential.user).thenReturn(user);
  });

  group('signIn', () {
    test('returns the signed-in user', () async {
      when(
        () => auth.signInWithEmailAndPassword(
          email: 'ada@mail.com',
          password: 'secret1',
        ),
      ).thenAnswer((_) async => credential);

      final result = await repository.signIn(
        email: 'ada@mail.com',
        password: 'secret1',
      );

      expect(
        result,
        const AppUser(id: 'uid', email: 'ada@mail.com', displayName: 'Ada L'),
      );
    });

    test('translates invalid-credential into a French AuthFailure', () {
      when(
        () => auth.signInWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(FirebaseAuthException(code: 'invalid-credential'));

      expect(
        () => repository.signIn(email: 'ada@mail.com', password: 'wrong1'),
        throwsA(
          isA<AuthFailure>().having(
            (f) => f.message,
            'message',
            'E-mail ou mot de passe incorrect.',
          ),
        ),
      );
    });
  });

  group('register', () {
    test(
      'creates the account and saves the full name as displayName',
      () async {
        when(
          () => auth.createUserWithEmailAndPassword(
            email: 'ada@mail.com',
            password: 'secret1',
          ),
        ).thenAnswer((_) async => credential);
        when(() => user.updateDisplayName('Ada L')).thenAnswer((_) async {});
        when(() => user.reload()).thenAnswer((_) async {});
        when(() => auth.currentUser).thenReturn(user);

        final result = await repository.register(
          fullName: 'Ada L',
          email: 'ada@mail.com',
          password: 'secret1',
        );

        expect(result.displayName, 'Ada L');
        verify(() => user.updateDisplayName('Ada L')).called(1);
      },
    );

    test('translates email-already-in-use into a French AuthFailure', () {
      when(
        () => auth.createUserWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(FirebaseAuthException(code: 'email-already-in-use'));

      expect(
        () => repository.register(
          fullName: 'Ada L',
          email: 'ada@mail.com',
          password: 'secret1',
        ),
        throwsA(
          isA<AuthFailure>().having(
            (f) => f.message,
            'message',
            'Cette adresse e-mail est déjà utilisée.',
          ),
        ),
      );
    });
  });

  group('mapAuthException', () {
    Failure map(String code) =>
        AuthRepositoryImpl.mapAuthException(FirebaseAuthException(code: code));

    test('maps every known code to a French message', () {
      expect(
        map('wrong-password').message,
        'E-mail ou mot de passe incorrect.',
      );
      expect(
        map('user-not-found').message,
        'E-mail ou mot de passe incorrect.',
      );
      expect(map('invalid-email').message, 'Adresse e-mail invalide.');
      expect(map('weak-password'), isA<AuthFailure>());
      expect(map('user-disabled').message, 'Ce compte a été désactivé.');
      expect(map('too-many-requests'), isA<AuthFailure>());
      expect(map('network-request-failed'), isA<NetworkFailure>());
    });

    test('never exposes the raw code for an unknown error', () {
      final failure = map('internal-error');
      expect(failure, isA<UnknownFailure>());
      expect(failure.message, 'Une erreur est survenue. Réessayez.');
    });
  });
}
