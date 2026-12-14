import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_buddy_ai_starter/core/error/failure.dart';
import 'package:study_buddy_ai_starter/features/auth/domain/entities/app_user.dart';
import 'package:study_buddy_ai_starter/features/auth/domain/usecases/sign_in.dart';
import 'package:study_buddy_ai_starter/features/auth/presentation/cubit/login_cubit.dart';
import 'package:study_buddy_ai_starter/features/auth/presentation/cubit/login_state.dart';

class MockSignIn extends Mock implements SignIn {}

void main() {
  late MockSignIn signIn;
  const user = AppUser(id: 'uid', email: 'ada@mail.com');

  setUp(() => signIn = MockSignIn());

  blocTest<LoginCubit, LoginState>(
    'emits [loading, success] when sign-in succeeds',
    setUp: () =>
        when(() => signIn(email: 'ada@mail.com', password: 'secret1'))
            .thenAnswer((_) async => user),
    build: () => LoginCubit(signIn),
    act: (cubit) => cubit.submit(email: 'ada@mail.com', password: 'secret1'),
    expect: () => const [
      LoginState(status: LoginStatus.loading),
      LoginState(status: LoginStatus.success),
    ],
  );

  blocTest<LoginCubit, LoginState>(
    'emits [loading, failure] with the French message on AuthFailure',
    setUp: () => when(
      () => signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenThrow(const AuthFailure('E-mail ou mot de passe incorrect.')),
    build: () => LoginCubit(signIn),
    act: (cubit) => cubit.submit(email: 'ada@mail.com', password: 'wrong1'),
    expect: () => const [
      LoginState(status: LoginStatus.loading),
      LoginState(
        status: LoginStatus.failure,
        errorMessage: 'E-mail ou mot de passe incorrect.',
      ),
    ],
  );

  blocTest<LoginCubit, LoginState>(
    'emits a generic message (never a raw error) on unexpected exception',
    setUp: () => when(
      () => signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenThrow(Exception('PlatformException(raw stack trace)')),
    build: () => LoginCubit(signIn),
    act: (cubit) => cubit.submit(email: 'ada@mail.com', password: 'secret1'),
    expect: () => const [
      LoginState(status: LoginStatus.loading),
      LoginState(
        status: LoginStatus.failure,
        errorMessage: 'Une erreur est survenue. Réessayez.',
      ),
    ],
  );

  blocTest<LoginCubit, LoginState>(
    'ignores a second submit while loading (no double submission)',
    build: () => LoginCubit(signIn),
    seed: () => const LoginState(status: LoginStatus.loading),
    act: (cubit) => cubit.submit(email: 'ada@mail.com', password: 'secret1'),
    expect: () => const <LoginState>[],
    verify: (_) => verifyZeroInteractions(signIn),
  );
}
