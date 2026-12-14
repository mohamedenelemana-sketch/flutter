import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/register.dart';
import 'register_state.dart';

class RegisterCubit extends Cubit<RegisterState> {
  RegisterCubit(this._register) : super(const RegisterState());

  final Register _register;

  /// Called by the page only after `validate()` and `save()` succeeded.
  Future<void> submit({
    required String fullName,
    required String email,
    required String password,
  }) async {
    if (state.isLoading) return; // no double submission
    emit(state.copyWith(status: RegisterStatus.loading));
    try {
      await _register(fullName: fullName, email: email, password: password);
      if (isClosed) return;
      emit(state.copyWith(status: RegisterStatus.success));
    } on Failure catch (f) {
      if (isClosed) return;
      emit(
        state.copyWith(status: RegisterStatus.failure, errorMessage: f.message),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: RegisterStatus.failure,
          errorMessage: const UnknownFailure().message,
        ),
      );
    }
  }
}
