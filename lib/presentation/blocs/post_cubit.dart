import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/errors/app_exception.dart';
import '../../domain/entities/post.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/create_post.dart';
import '../../domain/usecases/get_posts.dart';
import 'post_state.dart';

/// Loading, loaded and error states for the feed, as the brief asks.
///
/// The feed is a stream, so a post written on another device appears here without
/// anyone pulling to refresh.
class PostCubit extends Cubit<PostState> {
  PostCubit({
    required this.getPosts,
    required this.createPost,
    String sourceLabel = '',
  }) : super(PostState(sourceLabel: sourceLabel));

  final GetPosts getPosts;
  final CreatePost createPost;

  StreamSubscription<List<Post>>? _subscription;

  void start() {
    if (_subscription != null) {
      return;
    }
    emit(state.copyWith(status: PostStatus.loading, clearError: true));
    _subscription = getPosts().listen(
      (List<Post> posts) {
        emit(
          state.copyWith(
            status: PostStatus.loaded,
            posts: posts,
            clearError: true,
          ),
        );
      },
      onError: (Object error) {
        emit(
          state.copyWith(
            status: PostStatus.error,
            errorMessage: _messageFor(error),
          ),
        );
      },
    );
  }

  /// Re-subscribes for a fresh snapshot. It cancels the old subscription rather
  /// than closing the cubit, because the screen still needs the cubit afterwards.
  Future<void> refresh() async {
    await _subscription?.cancel();
    _subscription = null;
    emit(state.copyWith(status: PostStatus.loading, clearError: true));
    start();
  }

  /// Returns true when the post reached the data source.
  Future<bool> publish({required User author, required String content}) async {
    emit(state.copyWith(isPublishing: true, clearError: true));
    try {
      await createPost(
        Post(
          id: '',
          authorId: author.id,
          authorName: author.fullName,
          content: content.trim(),
          createdAt: DateTime.now(),
        ),
      );
      emit(state.copyWith(isPublishing: false));
      return true;
    } on AppException catch (error) {
      emit(state.copyWith(isPublishing: false, errorMessage: error.message));
      return false;
    } catch (error) {
      emit(
        state.copyWith(
          isPublishing: false,
          errorMessage: 'The post could not be published. Try again.',
        ),
      );
      return false;
    }
  }

  String _messageFor(Object error) {
    if (error is AppException) {
      return error.message;
    }
    return 'The feed could not be loaded. Pull down to try again.';
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
