import '../entities/post.dart';
import '../repositories/post_repository.dart';

/// Validates a new post and passes it to the repository.
class CreatePost {
  const CreatePost(this._repository);

  final PostRepository _repository;

  Future<void> call(Post post) {
    if (post.content.trim().isEmpty) {
      throw ArgumentError('A post needs some content');
    }
    return _repository.createPost(post);
  }
}
