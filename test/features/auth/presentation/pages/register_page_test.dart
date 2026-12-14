import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_buddy_ai_starter/features/auth/presentation/cubit/register_cubit.dart';
import 'package:study_buddy_ai_starter/features/auth/presentation/cubit/register_state.dart';
import 'package:study_buddy_ai_starter/features/auth/presentation/pages/register_page.dart';

class MockRegisterCubit extends MockCubit<RegisterState>
    implements RegisterCubit {}

void main() {
  late MockRegisterCubit cubit;

  setUp(() => cubit = MockRegisterCubit());

  Future<void> pumpView(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      home: BlocProvider<RegisterCubit>.value(
        value: cubit,
        child: const RegisterView(),
      ),
    ),
  );

  testWidgets('has exactly three fields', (tester) async {
    when(() => cubit.state).thenReturn(const RegisterState());
    await pumpView(tester);

    expect(find.byType(TextFormField), findsNWidgets(3));
  });

  testWidgets('shows field errors and makes no call when the form is invalid', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(const RegisterState());
    await pumpView(tester);

    await tester.enterText(find.byKey(const Key('register_email')), 'ada@');
    await tester.enterText(find.byKey(const Key('register_password')), '123');
    await tester.tap(find.byKey(const Key('register_submit')));
    await tester.pump();

    expect(find.text('Le nom complet est obligatoire.'), findsOneWidget);
    expect(find.text("Format d'e-mail invalide."), findsOneWidget);
    expect(
      find.text('Le mot de passe doit contenir au moins 6 caractères.'),
      findsOneWidget,
    );
    verifyNever(
      () => cubit.submit(
        fullName: any(named: 'fullName'),
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    );
  });

  testWidgets('sends the values saved by onSaved when the form is valid', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(const RegisterState());
    when(
      () => cubit.submit(
        fullName: any(named: 'fullName'),
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async {});
    await pumpView(tester);

    await tester.enterText(find.byKey(const Key('register_name')), ' Ada L ');
    await tester.enterText(
      find.byKey(const Key('register_email')),
      'ada@mail.com',
    );
    await tester.enterText(
      find.byKey(const Key('register_password')),
      'secret1',
    );
    await tester.tap(find.byKey(const Key('register_submit')));
    await tester.pump();

    verify(
      () => cubit.submit(
        fullName: 'Ada L',
        email: 'ada@mail.com',
        password: 'secret1',
      ),
    ).called(1);
  });

  testWidgets(
    'shows a progress indicator and disables the button while loading',
    (tester) async {
      when(() => cubit.state)
          .thenReturn(const RegisterState(status: RegisterStatus.loading));
      await pumpView(tester);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNull);
    },
  );
}
