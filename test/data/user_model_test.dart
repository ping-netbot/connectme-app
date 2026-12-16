import 'package:connectme_app/data/models/user_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('UserModel builder', () {
    test('sets only the fields it was given', () {
      final UserModel model = UserModel.builder()
          .setId('uid-1')
          .setFullName('Amr Elsherif')
          .setEmail('amr@example.com')
          .build();

      expect(model.fullName, 'Amr Elsherif');
      expect(model.photoBase64, isNull);
      expect(model.createdAt, isNull);
      expect(model.toJson().containsKey('photoBase64'), isFalse);
    });

    test('refuses to build an incomplete user', () {
      expect(
        () => UserModel.builder().setFullName('Amr').build(),
        throwsStateError,
      );
    });

    test('reports itself incomplete until id, name and email are set', () {
      final UserModelBuilder builder = UserModel.builder()
        ..setId('uid-1')
        ..setFullName('Amr');
      expect(builder.isComplete, isFalse);
      builder.setEmail('amr@example.com');
      expect(builder.isComplete, isTrue);
    });
  });

  group('UserModel json', () {
    test('round-trips through toJson and fromJson', () {
      final UserModel model = UserModel.builder()
          .setId('uid-1')
          .setFullName('Amr Elsherif')
          .setEmail('amr@example.com')
          .setPhotoBase64('abc123')
          .setCreatedAt(DateTime(2026, 12, 17, 9, 30))
          .build();

      final UserModel copy = UserModel.fromJson(model.toJson());

      expect(copy.id, 'uid-1');
      expect(copy.fullName, 'Amr Elsherif');
      expect(copy.email, 'amr@example.com');
      expect(copy.photoBase64, 'abc123');
      expect(copy.createdAt, DateTime(2026, 12, 17, 9, 30));
    });

    test('turns the document id into the entity id', () {
      final UserModel model = UserModel.fromJson(<String, dynamic>{
        'fullName': 'Amr',
        'email': 'amr@example.com',
      }, id: 'from-document');
      expect(model.toEntity().id, 'from-document');
    });
  });
}
