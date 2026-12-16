import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/errors/app_exception.dart';
import '../../domain/entities/post.dart';
import '../../services/firestore_service.dart';
import '../mappers/firebase_error_mapper.dart';
import '../models/post_model.dart';
import 'post_data_source.dart';

/// The real source: the community posts collection in Cloud Firestore.
class FirestorePostDataSource implements PostDataSource {
  FirestorePostDataSource(this._firestoreService);

  final FirestoreService _firestoreService;

  CollectionReference<Map<String, dynamic>> get _posts =>
      _firestoreService.posts;

  @override
  String get sourceLabel => 'Firestore';

  /// A Firestore snapshot stream, so a post written on another phone appears here
  /// without a refresh. Errors are translated before they leave the data layer.
  @override
  Stream<List<Post>> watchPosts() async* {
    try {
      final Query<Map<String, dynamic>> query = _posts.orderBy(
        'createdAt',
        descending: true,
      );
      await for (final QuerySnapshot<Map<String, dynamic>> snapshot
          in query.snapshots()) {
        yield snapshot.docs
            .map(
              (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
                  PostModel.fromJson(doc.data(), id: doc.id).toEntity(),
            )
            .toList(growable: false);
      }
    } catch (error) {
      throw AppException(FirebaseErrorMapper.map(error));
    }
  }

  @override
  Future<void> createPost(Post post) async {
    try {
      final PostModel model = PostModel.fromEntity(post);
      await _posts.add(<String, dynamic>{
        'authorId': model.authorId,
        'authorName': model.authorName,
        'content': model.content,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (error) {
      throw AppException(FirebaseErrorMapper.map(error));
    }
  }
}
