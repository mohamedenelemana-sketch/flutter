import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_buddy_ai_starter/features/auth/presentation/cubit/login_cubit.dart';
import 'package:study_buddy_ai_starter/features/auth/presentation/cubit/login_state.dart';
import 'package:study_buddy_ai_starter/features/auth/presentation/pages/login_page.dart';

class MockLoginCubit extends MockCubit<LoginState> implements LoginCubit {}

void main() {
  late MockLoginCubit cubit;

  setUp(() => cubit = MockLoginCubit());

  Future<void> pumpView(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      home: BlocProvider<LoginCubit>.value(
        value: cubit,
        child: const LoginView(),
      ),
    ),
  );

  testWidgets('shows field errors and makes no call when the form is invalid', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(const LoginState());
    await pumpView(tester);

    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pump();

    expect(find.text("L'e-mail est obligatoire."), findsOneWidget);
    expect(find.text('Le mot de passe est obligatoire.'), findsOneWidget);
    verifyNever(
      () => cubit.submit(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    );
  });

  testWidgets('sends the values saved by onSaved when the form is valid', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(const LoginState());
    when(
      () => cubit.submit(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async {});
    await pumpView(tester);

    await tester.enterText(
      find.byKey(const Key('login_email')),
      ' ada@mail.com ',
    );
    await tester.enterText(find.byKey(const Key('login_password')), 'secret1');
    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pump();

    verify(() => cubit.submit(email: 'ada@mail.com', password: 'secret1'))
        .called(1);
  });

  testWidgets(
    'shows a progress indicator and disables the button while loading',
    (tester) async {
      when(() => cubit.state)
          .thenReturn(const LoginState(status: LoginStatus.loading));
      await pumpView(tester);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNull);
    },
  );

  testWidgets('shows the French error message in a SnackBar on failure', (
    tester,
  ) async {
    whenListen(
      cubit,
      Stream.fromIterable(const [
        LoginState(
          status: LoginStatus.failure,
          errorMessage: 'E-mail ou mot de passe incorrect.',
        ),
      ]),
      initialState: const LoginState(),
    );
    await pumpView(tester);
    await tester.pump();

    expect(find.text('E-mail ou mot de passe incorrect.'), findsOneWidget);
  });
}
