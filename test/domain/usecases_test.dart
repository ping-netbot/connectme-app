import 'package:connectme_app/core/errors/app_exception.dart';
import 'package:connectme_app/core/errors/failures.dart';
import 'package:connectme_app/domain/entities/donation.dart';
import 'package:connectme_app/domain/entities/post.dart';
import 'package:connectme_app/domain/usecases/authorize_profile_access.dart';
import 'package:connectme_app/domain/usecases/create_post.dart';
import 'package:connectme_app/domain/usecases/get_posts.dart';
import 'package:connectme_app/domain/usecases/make_donation.dart';
import 'package:connectme_app/domain/repositories/biometric_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

class FakeBiometricRepository implements BiometricRepository {
  FakeBiometricRepository({this.available = true, this.passes = true});

  final bool available;
  final bool passes;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<bool> authenticate({required String reason}) async => passes;
}

void main() {
  group('GetPosts', () {
    test('hands back what the repository streams', () async {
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
      final List<Post> posts = await GetPosts(repository)().first;
      expect(posts.single.content, 'Hello');
      await repository.dispose();
    });
  });

  group('CreatePost', () {
    test('refuses blank content before it reaches the repository', () {
      final FakePostRepository repository = FakePostRepository();
      expect(
        () => CreatePost(repository)(
          Post(
            id: '',
            authorId: 'a',
            authorName: 'A',
            content: '   ',
            createdAt: DateTime(2026, 12, 17),
          ),
        ),
        throwsArgumentError,
      );
    });
  });

  group('MakeDonation', () {
    test('refuses an amount under the minimum', () {
      final FakeDonationGateway gateway = FakeDonationGateway();
      expect(
        () => MakeDonation(gateway)(const Donation(amount: 0.5)),
        throwsArgumentError,
      );
      expect(gateway.charges, isEmpty);
    });

    test('refuses an amount over the maximum', () {
      final FakeDonationGateway gateway = FakeDonationGateway();
      expect(
        () => MakeDonation(gateway)(const Donation(amount: 900)),
        throwsArgumentError,
      );
    });

    test('passes a valid donation to the gateway once', () async {
      final FakeDonationGateway gateway = FakeDonationGateway();
      final String reference = await MakeDonation(gateway)(
        const Donation(amount: 10),
      );
      expect(reference, 'REF-1');
      expect(gateway.charges.single.amount, 10);
    });
  });

  group('AuthorizeProfileAccess', () {
    test('grants access when the scan passes', () async {
      final ProfileAccessResult result = await AuthorizeProfileAccess(
        FakeBiometricRepository(),
      )();
      expect(result.granted, isTrue);
    });

    test('denies access when the scan fails', () async {
      final ProfileAccessResult result = await AuthorizeProfileAccess(
        FakeBiometricRepository(passes: false),
      )();
      expect(result.granted, isFalse);
      expect(result.message, contains('did not pass'));
    });

    test('says so when the device has no biometrics', () async {
      final ProfileAccessResult result = await AuthorizeProfileAccess(
        FakeBiometricRepository(available: false),
      )();
      expect(result.granted, isFalse);
      expect(result.message, contains('no fingerprint'));
    });
  });

  group('AppException', () {
    test('carries the failure message', () {
      const AppException exception = AppException(
        AuthFailure('Wrong password'),
      );
      expect(exception.message, 'Wrong password');
    });
  });
}
