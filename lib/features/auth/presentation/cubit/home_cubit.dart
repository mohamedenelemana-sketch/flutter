import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/sign_out.dart';
import '../../domain/usecases/watch_auth_state.dart';
import 'home_state.dart';

/// Placeholder home (until F2): shows the signed-in user and signs out.
class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._watchAuthState, this._signOut)
    : super(HomeState(user: _watchAuthState.currentUser)) {
    _subscription = _watchAuthState().listen(
      (user) => emit(HomeState(user: user)),
    );
  }

  final WatchAuthState _watchAuthState;
  final SignOut _signOut;
  late final StreamSubscription<Object?> _subscription;

  Future<void> signOut() async {
    try {
      await _signOut();
    } on Failure catch (f) {
      if (!isClosed) emit(HomeState(user: state.user, errorMessage: f.message));
    }
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
