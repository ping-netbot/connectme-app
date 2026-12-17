import '../../domain/entities/post.dart';

/// The contract every post source implements.
///
/// The factory below hands out one of these, so the repository never decides
/// where posts come from and a new source (a REST API, a test double) is a new
/// class rather than an edit.
abstract class PostDataSource {
  Stream<List<Post>> watchPosts();

  Future<void> createPost(Post post);

  /// Shown in the app so a reviewer can see which source answered.
  String get sourceLabel;
}
