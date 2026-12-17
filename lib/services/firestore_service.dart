import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/firestore_paths.dart';

/// Singleton Pattern, as the brief requires: one Firestore entry point for the
/// whole app lifecycle.
///
/// The constructor is private and [instance] is the only way in, so two parts of
/// the app cannot end up holding different Firestore handles. GetIt registers this
/// same instance in injection.dart rather than constructing a second one.
class FirestoreService {
  FirestoreService._();

  static final FirestoreService _instance = FirestoreService._();

  static FirestoreService get instance => _instance;

  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get posts =>
      _firestore.collection(FirestorePaths.posts);

  CollectionReference<Map<String, dynamic>> get users =>
      _firestore.collection(FirestorePaths.users);
}
