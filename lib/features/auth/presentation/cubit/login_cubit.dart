import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/sign_in.dart';
import 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._signIn) : super(const LoginState());

  final SignIn _signIn;

  /// Called by the page only after `validate()` and `save()` succeeded.
  Future<void> submit({required String email, required String password}) async {
    if (state.isLoading) return; // no double submission
    emit(state.copyWith(status: LoginStatus.loading));
    try {
      await _signIn(email: email, password: password);
      if (isClosed) return;
      emit(state.copyWith(status: LoginStatus.success));
    } on Failure catch (f) {
      if (isClosed) return;
      emit(
        state.copyWith(status: LoginStatus.failure, errorMessage: f.message),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: LoginStatus.failure,
          errorMessage: const UnknownFailure().message,
        ),
      );
    }
  }
}
