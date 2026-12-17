import '../entities/post.dart';
import '../repositories/post_repository.dart';

/// One use case, one job: hand the feed to whoever is watching.
class GetPosts {
  const GetPosts(this._repository);

  final PostRepository _repository;

  Stream<List<Post>> call() => _repository.watchPosts();
}
