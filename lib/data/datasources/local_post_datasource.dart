import 'dart:async';

import '../../domain/entities/post.dart';
import 'post_data_source.dart';

/// The local source, used in two situations:
///
/// * no Firebase project is attached, so the app still runs and can be reviewed;
/// * Firestore is unreachable, where the same class acts as the cache the factory
///   falls back to.
///
/// It keeps posts in memory and streams them, so the feed behaves like the real
/// one while the app is open.
class LocalPostDataSource implements PostDataSource {
  LocalPostDataSource({List<Post>? seed})
    : _posts = List<Post>.of(seed ?? _demoPosts()) {
    _controller = StreamController<List<Post>>.broadcast();
  }

  final List<Post> _posts;
  late final StreamController<List<Post>> _controller;

  @override
  String get sourceLabel => 'local cache';

  /// Every listener gets the current list immediately, then each change. A
  /// broadcast controller alone would drop the first list for a late listener.
  @override
  Stream<List<Post>> watchPosts() async* {
    yield List<Post>.unmodifiable(_posts);
    yield* _controller.stream;
  }

  @override
  Future<void> createPost(Post post) async {
    _posts.insert(0, post);
    _emit();
  }

  void _emit() {
    if (_controller.isClosed) {
      return;
    }
    _controller.add(List<Post>.unmodifiable(_posts));
  }

  Future<void> dispose() => _controller.close();

  static List<Post> _demoPosts() {
    final DateTime now = DateTime.now();
    return <Post>[
      Post(
        id: 'demo-1',
        authorId: 'demo-mariam',
        authorName: 'Mariam Adel',
        content:
            'Morning walk along the Nile before work. Anyone else in Cairo up '
            'this early?',
        createdAt: now.subtract(const Duration(minutes: 12)),
      ),
      Post(
        id: 'demo-2',
        authorId: 'demo-youssef',
        authorName: 'Youssef Hany',
        content:
            'Shipped the community app beta to two testers tonight. First real '
            'feedback lands tomorrow.',
        createdAt: now.subtract(const Duration(hours: 3)),
      ),
      Post(
        id: 'demo-3',
        authorId: 'demo-salma',
        authorName: 'Salma Nabil',
        content:
            'Looking for a Flutter study group in Alexandria. Two evenings a '
            'week, coffee included.',
        createdAt: now.subtract(const Duration(days: 1, hours: 2)),
      ),
    ];
  }
}
