import 'dart:async';

import 'package:connectme_app/domain/entities/donation.dart';
import 'package:connectme_app/domain/entities/post.dart';
import 'package:connectme_app/domain/entities/user.dart';
import 'package:connectme_app/domain/repositories/auth_repository.dart';
import 'package:connectme_app/domain/repositories/donation_gateway.dart';
import 'package:connectme_app/domain/repositories/post_repository.dart';

/// A repository that answers from memory, so the use case and cubit tests never
/// touch Firebase.
class FakePostRepository implements PostRepository {
  FakePostRepository({List<Post>? posts, this.failure})
    : _posts = List<Post>.of(posts ?? <Post>[]);

  final List<Post> _posts;
  final Object? failure;
  final StreamController<List<Post>> controller =
      StreamController<List<Post>>.broadcast();

  Post? lastCreated;

  @override
  Stream<List<Post>> watchPosts() async* {
    if (failure != null) {
      throw failure!;
    }
    yield List<Post>.unmodifiable(_posts);
    yield* controller.stream;
  }

  @override
  Future<void> createPost(Post post) async {
    if (failure != null) {
      throw failure!;
    }
    lastCreated = post;
    _posts.insert(0, post);
    controller.add(List<Post>.unmodifiable(_posts));
  }

  Future<void> dispose() => controller.close();
}

/// A session that the test drives directly.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.currentUser});

  final StreamController<User?> _controller =
      StreamController<User?>.broadcast();

  @override
  User? currentUser;

  Object? signInFailure;
  Object? signUpFailure;

  @override
  Stream<User?> authStateChanges() async* {
    yield currentUser;
    yield* _controller.stream;
  }

  void emit(User? user) {
    currentUser = user;
    _controller.add(user);
  }

  @override
  Future<User> signIn({required String email, required String password}) async {
    if (signInFailure != null) {
      throw signInFailure!;
    }
    final User user = User(id: 'uid-1', fullName: 'Amr', email: email);
    emit(user);
    return user;
  }

  @override
  Future<User> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    if (signUpFailure != null) {
      throw signUpFailure!;
    }
    final User user = User(id: 'uid-2', fullName: fullName, email: email);
    emit(user);
    return user;
  }

  @override
  Future<void> signOut() async => emit(null);

  Future<void> dispose() => _controller.close();
}

/// Records what it was asked to charge.
class FakeDonationGateway implements DonationGateway {
  final List<Donation> charges = <Donation>[];

  @override
  Future<String> charge(Donation donation) async {
    charges.add(donation);
    return 'REF-1';
  }
}
