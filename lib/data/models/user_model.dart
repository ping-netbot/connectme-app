import '../../domain/entities/user.dart';

/// The user document as Firestore stores it.
///
/// Built with a builder, as the brief asks: sign-up only knows a name and an
/// email, so only those are set and everything else stays absent from the
/// document until something actually fills it.
class UserModel {
  const UserModel._({
    required this.id,
    required this.fullName,
    required this.email,
    this.photoBase64,
    this.createdAt,
  });

  final String id;
  final String fullName;
  final String email;
  final String? photoBase64;
  final DateTime? createdAt;

  /// Starts a new builder. This is the only way the app constructs a user.
  static UserModelBuilder builder() => UserModelBuilder();

  factory UserModel.fromJson(Map<String, dynamic> json, {String? id}) {
    final Object? created = json['createdAt'];
    return UserModel._(
      id: id ?? json['id'] as String? ?? '',
      fullName: json['fullName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      photoBase64: json['photoBase64'] as String?,
      createdAt: created is String ? DateTime.tryParse(created) : null,
    );
  }

  /// Only the fields that hold a value are written, so the document stays clean.
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = <String, dynamic>{
      'id': id,
      'fullName': fullName,
      'email': email,
    };
    if (photoBase64 != null) {
      json['photoBase64'] = photoBase64;
    }
    if (createdAt != null) {
      json['createdAt'] = createdAt!.toIso8601String();
    }
    return json;
  }

  User toEntity() {
    return User(
      id: id,
      fullName: fullName,
      email: email,
      photoBase64: photoBase64,
      createdAt: createdAt,
    );
  }

  static UserModel fromEntity(User user) {
    return UserModel._(
      id: user.id,
      fullName: user.fullName,
      email: user.email,
      photoBase64: user.photoBase64,
      createdAt: user.createdAt,
    );
  }
}

/// Builder for [UserModel].
///
/// Why: a user is assembled from different sources at different times (sign-up,
/// the profile photo update, the stored document). A builder lets each caller set
/// exactly the fields it knows and nothing more, instead of passing a long
/// constructor of nulls around.
class UserModelBuilder {
  String? _id;
  String? _fullName;
  String? _email;
  String? _photoBase64;
  DateTime? _createdAt;

  UserModelBuilder setId(String value) {
    _id = value;
    return this;
  }

  UserModelBuilder setFullName(String value) {
    _fullName = value;
    return this;
  }

  UserModelBuilder setEmail(String value) {
    _email = value;
    return this;
  }

  UserModelBuilder setPhotoBase64(String value) {
    _photoBase64 = value;
    return this;
  }

  UserModelBuilder setCreatedAt(DateTime value) {
    _createdAt = value;
    return this;
  }

  /// True once the three fields a user cannot exist without are present.
  bool get isComplete =>
      (_id ?? '').isNotEmpty &&
      (_fullName ?? '').isNotEmpty &&
      (_email ?? '').isNotEmpty;

  UserModel build() {
    if (!isComplete) {
      throw StateError(
        'A user needs an id, a full name and an email before it can be built',
      );
    }
    return UserModel._(
      id: _id!,
      fullName: _fullName!,
      email: _email!,
      photoBase64: _photoBase64,
      createdAt: _createdAt,
    );
  }
}
