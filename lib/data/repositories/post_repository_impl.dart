import '../../domain/entities/post.dart';
import '../../domain/repositories/post_repository.dart';
import '../datasources/post_data_source.dart';
import '../datasources/post_data_source_factory.dart';

/// The only class that knows a data source exists.
///
/// It asks the factory for a source once and forwards every call to it, which is
/// why swapping Firestore for the local cache (or for a test double) changes
/// nothing above this file.
class PostRepositoryImpl implements PostRepository {
  PostRepositoryImpl({
    PostDataSourceFactory? factory,
    PostDataSource? dataSource,
  }) : _dataSource =
           dataSource ?? (factory ?? const PostDataSourceFactory()).create();

  final PostDataSource _dataSource;

  /// Which source this repository ended up with, shown in the app's debug line.
  String get sourceLabel => _dataSource.sourceLabel;

  @override
  Stream<List<Post>> watchPosts() => _dataSource.watchPosts();

  @override
  Future<void> createPost(Post post) => _dataSource.createPost(post);
}
