import '../entities/app_user.dart';

/// Contract of the authentication backend.
///
/// Implementations throw a `Failure` (see `core/error/failure.dart`) on error.
abstract interface class AuthRepository {
  Stream<AppUser?> authStateChanges();

  AppUser? get currentUser;

  Future<AppUser> signIn({required String email, required String password});

  /// Creates the account and stores [fullName] as the profile display name.
  Future<AppUser> register({
    required String fullName,
    required String email,
    required String password,
  });

  Future<void> signOut();
}
