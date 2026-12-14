import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_buddy_ai_starter/core/error/failure.dart';
import 'package:study_buddy_ai_starter/features/auth/domain/entities/app_user.dart';
import 'package:study_buddy_ai_starter/features/auth/domain/usecases/register.dart';
import 'package:study_buddy_ai_starter/features/auth/presentation/cubit/register_cubit.dart';
import 'package:study_buddy_ai_starter/features/auth/presentation/cubit/register_state.dart';

class MockRegister extends Mock implements Register {}

void main() {
  late MockRegister register;
  const user = AppUser(id: 'uid', email: 'ada@mail.com', displayName: 'Ada L');

  setUp(() => register = MockRegister());

  blocTest<RegisterCubit, RegisterState>(
    'emits [loading, success] when the account is created',
    setUp: () => when(
      () => register(
        fullName: 'Ada L',
        email: 'ada@mail.com',
        password: 'secret1',
      ),
    ).thenAnswer((_) async => user),
    build: () => RegisterCubit(register),
    act: (cubit) => cubit.submit(
      fullName: 'Ada L',
      email: 'ada@mail.com',
      password: 'secret1',
    ),
    expect: () => const [
      RegisterState(status: RegisterStatus.loading),
      RegisterState(status: RegisterStatus.success),
    ],
  );

  blocTest<RegisterCubit, RegisterState>(
    'emits [loading, failure] when the email is already used',
    setUp: () => when(
      () => register(
        fullName: any(named: 'fullName'),
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenThrow(const AuthFailure('Cette adresse e-mail est déjà utilisée.')),
    build: () => RegisterCubit(register),
    act: (cubit) => cubit.submit(
      fullName: 'Ada L',
      email: 'ada@mail.com',
      password: 'secret1',
    ),
    expect: () => const [
      RegisterState(status: RegisterStatus.loading),
      RegisterState(
        status: RegisterStatus.failure,
        errorMessage: 'Cette adresse e-mail est déjà utilisée.',
      ),
    ],
  );

  blocTest<RegisterCubit, RegisterState>(
    'ignores a second submit while loading (no double submission)',
    build: () => RegisterCubit(register),
    seed: () => const RegisterState(status: RegisterStatus.loading),
    act: (cubit) => cubit.submit(
      fullName: 'Ada L',
      email: 'ada@mail.com',
      password: 'secret1',
    ),
    expect: () => const <RegisterState>[],
    verify: (_) => verifyZeroInteractions(register),
  );
}
