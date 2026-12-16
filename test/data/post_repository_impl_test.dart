import 'dart:async';

import 'package:connectme_app/data/datasources/local_post_datasource.dart';
import 'package:connectme_app/data/repositories/post_repository_impl.dart';
import 'package:connectme_app/domain/entities/post.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the repository forwards reads and writes to its source', () async {
    final LocalPostDataSource source = LocalPostDataSource(seed: <Post>[]);
    final PostRepositoryImpl repository = PostRepositoryImpl(
      dataSource: source,
    );

    final Completer<List<Post>> received = Completer<List<Post>>();
    final StreamSubscription<List<Post>> subscription = repository
        .watchPosts()
        .listen((List<Post> posts) {
          if (posts.isNotEmpty && !received.isCompleted) {
            received.complete(posts);
          }
        });

    await repository.createPost(
      Post(
        id: '',
        authorId: 'uid-1',
        authorName: 'Amr',
        content: 'First post',
        createdAt: DateTime(2026, 12, 17),
      ),
    );

    final List<Post> posts = await received.future;
    expect(posts.single.content, 'First post');
    expect(repository.sourceLabel, 'local cache');

    await subscription.cancel();
    await source.dispose();
  });

  test('the local source starts with the demo feed', () async {
    final LocalPostDataSource source = LocalPostDataSource();
    final List<Post> posts = await source.watchPosts().first;
    expect(posts.length, 3);
    await source.dispose();
  });
}
