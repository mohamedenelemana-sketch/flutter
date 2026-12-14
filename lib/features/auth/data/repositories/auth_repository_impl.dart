import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/app_user_model.dart';

/// Firebase Authentication only. No Firestore write in this iteration (spec F1).
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._auth);

  final FirebaseAuth _auth;

  @override
  Stream<AppUser?> authStateChanges() =>
      _auth.userChanges().map((user) => user == null ? null : _toEntity(user));

  @override
  AppUser? get currentUser {
    final user = _auth.currentUser;
    return user == null ? null : _toEntity(user);
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return _toEntity(_requireUser(credential.user));
    } on FirebaseAuthException catch (e) {
      throw mapAuthException(e);
    } on Failure {
      rethrow;
    } catch (_) {
      throw const UnknownFailure();
    }
  }

  @override
  Future<AppUser> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = _requireUser(credential.user);
      await user.updateDisplayName(fullName);
      await user.reload();
      return _toEntity(_auth.currentUser ?? user);
    } on FirebaseAuthException catch (e) {
      throw mapAuthException(e);
    } on Failure {
      rethrow;
    } catch (_) {
      throw const UnknownFailure();
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on FirebaseAuthException catch (e) {
      throw mapAuthException(e);
    } catch (_) {
      throw const UnknownFailure();
    }
  }

  User _requireUser(User? user) {
    if (user == null) throw const UnknownFailure();
    return user;
  }

  AppUser _toEntity(User user) =>
      AppUserModel.fromFirebaseUser(user).toEntity();

  /// Translates a [FirebaseAuthException] code into a French, user-safe [Failure].
  static Failure mapAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
      case 'INVALID_LOGIN_CREDENTIALS':
        return const AuthFailure('E-mail ou mot de passe incorrect.');
      case 'email-already-in-use':
        return const AuthFailure('Cette adresse e-mail est déjà utilisée.');
      case 'invalid-email':
        return const AuthFailure('Adresse e-mail invalide.');
      case 'weak-password':
        return const AuthFailure(
          'Mot de passe trop faible (6 caractères minimum).',
        );
      case 'user-disabled':
        return const AuthFailure('Ce compte a été désactivé.');
      case 'too-many-requests':
        return const AuthFailure(
          'Trop de tentatives. Patientez un moment puis réessayez.',
        );
      case 'network-request-failed':
        return const NetworkFailure('Pas de connexion Internet. Réessayez.');
      case 'operation-not-allowed':
        return const AuthFailure(
          'La connexion par e-mail est désactivée pour cette application.',
        );
      default:
        return const UnknownFailure();
    }
  }
}
