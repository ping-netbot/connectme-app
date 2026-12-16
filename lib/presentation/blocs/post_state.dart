import '../../domain/entities/post.dart';

enum PostStatus { initial, loading, loaded, error }

class PostState {
  const PostState({
    this.status = PostStatus.initial,
    this.posts = const <Post>[],
    this.errorMessage,
    this.isPublishing = false,
    this.sourceLabel = '',
  });

  final PostStatus status;
  final List<Post> posts;
  final String? errorMessage;
  final bool isPublishing;

  /// Which data source answered ("Firestore" or "local cache"), shown in the app
  /// so it is never a guess where the feed came from.
  final String sourceLabel;

  bool get isEmpty => status == PostStatus.loaded && posts.isEmpty;

  PostState copyWith({
    PostStatus? status,
    List<Post>? posts,
    String? errorMessage,
    bool? isPublishing,
    String? sourceLabel,
    bool clearError = false,
  }) {
    return PostState(
      status: status ?? this.status,
      posts: posts ?? this.posts,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isPublishing: isPublishing ?? this.isPublishing,
      sourceLabel: sourceLabel ?? this.sourceLabel,
    );
  }
}
