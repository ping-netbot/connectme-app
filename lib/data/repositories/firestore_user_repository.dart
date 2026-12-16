import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/errors/app_exception.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/user_repository.dart';
import '../../services/firestore_service.dart';
import '../mappers/firebase_error_mapper.dart';
import '../models/user_model.dart';

/// Reads and updates the `users/{uid}` document.
///
/// The photo is stored as a base64 field on the document, which is what the brief
/// asks for ("uploaded to Firestore"). Firebase Storage would be the production
/// choice for large images; the size guard in the image service keeps the document
/// inside Firestore's 1 MB limit.
class FirestoreUserRepository implements UserRepository {
  FirestoreUserRepository(this._firestoreService);

  final FirestoreService _firestoreService;

  @override
  Future<User> fetchProfile(String userId) async {
    try {
      final snapshot = await _firestoreService.users.doc(userId).get();
      final Map<String, dynamic>? data = snapshot.data();
      if (data == null) {
        throw const AppException(
          FirestoreFailure('This profile document is missing.'),
        );
      }
      return UserModel.fromJson(data, id: userId).toEntity();
    } catch (error) {
      if (error is AppException) {
        rethrow;
      }
      throw AppException(FirebaseErrorMapper.map(error));
    }
  }

  @override
  Future<void> updatePhoto({
    required String userId,
    required String photoBase64,
  }) async {
    try {
      await _firestoreService.users.doc(userId).set(<String, dynamic>{
        'photoBase64': photoBase64,
      }, SetOptions(merge: true));
    } catch (error) {
      throw AppException(FirebaseErrorMapper.map(error));
    }
  }
}
