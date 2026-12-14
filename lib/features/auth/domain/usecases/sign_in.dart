import '../../../../core/error/failure.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';
import '../validators/auth_validators.dart';

class SignIn {
  const SignIn(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call({required String email, required String password}) {
    final error =
        AuthValidators.email(email) ?? AuthValidators.password(password);
    if (error != null) throw ValidationFailure(error);
    return _repository.signIn(
      email: email.trim().toLowerCase(),
      password: password,
    );
  }
}
