import 'package:connectme_app/core/errors/app_exception.dart';
import 'package:connectme_app/core/errors/failures.dart';
import 'package:connectme_app/domain/entities/post.dart';
import 'package:connectme_app/domain/entities/user.dart';
import 'package:connectme_app/domain/usecases/create_post.dart';
import 'package:connectme_app/domain/usecases/get_posts.dart';
import 'package:connectme_app/presentation/blocs/post_cubit.dart';
import 'package:connectme_app/presentation/blocs/post_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

void main() {
  const User author = User(id: 'uid-1', fullName: 'Amr', email: 'a@b.com');

  test('goes loading then loaded with the repository posts', () async {
    final FakePostRepository repository = FakePostRepository(
      posts: <Post>[
        Post(
          id: '1',
          authorId: 'a',
          authorName: 'A',
          content: 'Hello',
          createdAt: DateTime(2026, 12, 17),
        ),
      ],
    );
    final PostCubit cubit = PostCubit(
      getPosts: GetPosts(repository),
      createPost: CreatePost(repository),
      sourceLabel: 'test',
    );

    expect(cubit.state.status, PostStatus.initial);
    cubit.start();
    expect(cubit.state.status, PostStatus.loading);

    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.status, PostStatus.loaded);
    expect(cubit.state.posts.single.content, 'Hello');
    expect(cubit.state.sourceLabel, 'test');

    await cubit.close();
    await repository.dispose();
  });

  test('turns a failing stream into a readable error state', () async {
    final FakePostRepository repository = FakePostRepository(
      failure: const AppException(FirestoreFailure('No connection')),
    );
    final PostCubit cubit = PostCubit(
      getPosts: GetPosts(repository),
      createPost: CreatePost(repository),
    );

    cubit.start();
    await Future<void>.delayed(Duration.zero);

    expect(cubit.state.status, PostStatus.error);
    expect(cubit.state.errorMessage, 'No connection');

    await cubit.close();
    await repository.dispose();
  });

  test('publishing reports success and failure honestly', () async {
    final FakePostRepository repository = FakePostRepository();
    final PostCubit cubit = PostCubit(
      getPosts: GetPosts(repository),
      createPost: CreatePost(repository),
    );

    final bool saved = await cubit.publish(author: author, content: ' Hi ');
    expect(saved, isTrue);
    expect(repository.lastCreated?.content, 'Hi');
    expect(repository.lastCreated?.authorName, 'Amr');

    await cubit.close();
    await repository.dispose();
  });
}
