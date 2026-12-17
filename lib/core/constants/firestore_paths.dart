/// Firestore collection names in one place, so a typo cannot silently create a
/// second collection and a rename is a single edit.
class FirestorePaths {
  const FirestorePaths._();

  static const String posts = 'posts';
  static const String users = 'users';
}
