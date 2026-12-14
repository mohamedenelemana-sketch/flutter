/// Pure Dart form rules shared by the login and signup screens.
///
/// Each method returns a French error message, or `null` when the value is valid.
abstract final class AuthValidators {
  /// Firebase Authentication refuses passwords shorter than 6 characters.
  static const int minPasswordLength = 6;
  static const int minNameLength = 2;
  static const int maxNameLength = 40;

  static final RegExp _emailRegExp = RegExp(
    r'^[\w.+-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}$',
  );

  static String? fullName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return 'Le nom complet est obligatoire.';
    if (name.length < minNameLength || name.length > maxNameLength) {
      return 'Le nom doit contenir entre $minNameLength et $maxNameLength caractères.';
    }
    return null;
  }

  static String? email(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return "L'e-mail est obligatoire.";
    if (!_emailRegExp.hasMatch(email)) return "Format d'e-mail invalide.";
    return null;
  }

  static String? password(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return 'Le mot de passe est obligatoire.';
    if (password.length < minPasswordLength) {
      return 'Le mot de passe doit contenir au moins $minPasswordLength caractères.';
    }
    return null;
  }
}
