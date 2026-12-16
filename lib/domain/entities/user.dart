/// A community member, as the rest of the app sees them.
///
/// Plain data with no Firebase, no JSON and no plugin types: the presentation
/// layer can depend on this and nothing else.
class User {
  const User({
    required this.id,
    required this.fullName,
    required this.email,
    this.photoBase64,
    this.createdAt,
  });

  final String id;
  final String fullName;
  final String email;

  /// The profile photo as a base64 string, stored on the user document.
  final String? photoBase64;

  final DateTime? createdAt;

  bool get hasPhoto => photoBase64 != null && photoBase64!.isNotEmpty;

  User copyWith({
    String? fullName,
    String? email,
    String? photoBase64,
    DateTime? createdAt,
  }) {
    return User(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      photoBase64: photoBase64 ?? this.photoBase64,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
