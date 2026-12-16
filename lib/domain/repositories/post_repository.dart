import '../entities/post.dart';

/// What the app needs from posts, with no hint of where they come from.
///
/// The implementation decides between Firestore and the local cache; the domain
/// and the presentation layer never know which one answered.
abstract class PostRepository {
  /// Live feed: emits a new list every time Firestore reports a change.
  Stream<List<Post>> watchPosts();

  Future<void> createPost(Post post);
}
