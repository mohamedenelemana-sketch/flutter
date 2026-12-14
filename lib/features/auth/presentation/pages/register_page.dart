import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_routes.dart';
import '../../domain/validators/auth_validators.dart';
import '../cubit/register_cubit.dart';
import '../cubit/register_state.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/submit_button.dart';

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<RegisterCubit>(),
      child: const RegisterView(),
    );
  }
}

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Filled ONLY by each field's onSaved.
  String _fullName = '';
  String _email = '';
  String _password = '';

  void _submit() {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return; // invalid: no network call
    form.save();
    context.read<RegisterCubit>().submit(
      fullName: _fullName,
      email: _email,
      password: _password,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<RegisterCubit, RegisterState>(
      listener: (context, state) {
        if (state.status == RegisterStatus.failure &&
            state.errorMessage != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
        } else if (state.status == RegisterStatus.success) {
          context.go(AppRoutes.home);
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Créer un compte')),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: BlocBuilder<RegisterCubit, RegisterState>(
                builder: (context, state) => Form(
                  key: _formKey,
                  child: AutofillGroup(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AuthTextField(
                          key: const Key('register_name'),
                          label: 'Nom complet',
                          hint: 'Prénom Nom',
                          icon: Icons.person_outline,
                          keyboardType: TextInputType.name,
                          autofillHints: const [AutofillHints.name],
                          enabled: !state.isLoading,
                          validator: AuthValidators.fullName,
                          onSaved: (value) => _fullName = value?.trim() ?? '',
                        ),
                        const SizedBox(height: 16),
                        AuthTextField(
                          key: const Key('register_email'),
                          label: 'E-mail',
                          hint: 'exemple@email.com',
                          icon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [AutofillHints.email],
                          enabled: !state.isLoading,
                          validator: AuthValidators.email,
                          onSaved: (value) => _email = value?.trim() ?? '',
                        ),
                        const SizedBox(height: 16),
                        AuthTextField(
                          key: const Key('register_password'),
                          label: 'Mot de passe',
                          hint: '6 caractères minimum',
                          icon: Icons.lock_outline,
                          isPassword: true,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.newPassword],
                          enabled: !state.isLoading,
                          validator: AuthValidators.password,
                          onSaved: (value) => _password = value ?? '',
                          onFieldSubmitted: (_) {
                            if (!state.isLoading) _submit();
                          },
                        ),
                        const SizedBox(height: 24),
                        SubmitButton(
                          key: const Key('register_submit'),
                          label: 'Créer mon compte',
                          isLoading: state.isLoading,
                          onPressed: _submit,
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: state.isLoading
                              ? null
                              : () => context.go(AppRoutes.login),
                          child: const Text('Déjà un compte ? Se connecter'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
