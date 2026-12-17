/// The sign-up and sign-in rules, kept out of the widgets so they can be unit
/// tested without building a form.
class Validators {
  const Validators._();

  /// The brief's rule: the first letter of the name must be a capital.
  static String? fullName(String? value) {
    final String name = (value ?? '').trim();
    if (name.isEmpty) {
      return 'Enter your full name';
    }
    if (name.length < 2) {
      return 'Enter at least two letters';
    }
    final String first = name.substring(0, 1);
    if (first != first.toUpperCase()) {
      return 'Start the name with a capital letter';
    }
    return null;
  }

  /// The brief's rule: the email must contain an @.
  static String? email(String? value) {
    final String email = (value ?? '').trim();
    if (email.isEmpty) {
      return 'Enter your email';
    }
    if (!email.contains('@') || email.startsWith('@') || email.endsWith('@')) {
      return 'Enter an email that contains @';
    }
    return null;
  }

  /// The brief's rule: at least six characters.
  static String? password(String? value) {
    final String password = value ?? '';
    if (password.isEmpty) {
      return 'Enter a password';
    }
    if (password.length < 6) {
      return 'Use at least 6 characters';
    }
    return null;
  }

  /// The brief's rule: the confirmation must match the password.
  static String? confirmPassword(String? value, String password) {
    final String confirmation = value ?? '';
    if (confirmation.isEmpty) {
      return 'Repeat the password';
    }
    if (confirmation != password) {
      return 'The passwords do not match';
    }
    return null;
  }

  /// A post may not be blank or absurdly long.
  static String? postContent(String? value) {
    final String content = (value ?? '').trim();
    if (content.isEmpty) {
      return 'Write something before posting';
    }
    if (content.length > 500) {
      return 'Keep the post under 500 characters';
    }
    return null;
  }
}
