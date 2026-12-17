import 'package:connectme_app/data/models/post_model.dart';
import 'package:connectme_app/domain/entities/post.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('round-trips through toJson and fromJson', () {
    final PostModel model = PostModel(
      id: 'post-1',
      authorId: 'uid-1',
      authorName: 'Amr Elsherif',
      content: 'Hello community',
      createdAt: DateTime(2026, 12, 17, 10),
    );

    final PostModel copy = PostModel.fromJson(model.toJson());

    expect(copy.id, 'post-1');
    expect(copy.authorId, 'uid-1');
    expect(copy.authorName, 'Amr Elsherif');
    expect(copy.content, 'Hello community');
    expect(copy.createdAt, DateTime(2026, 12, 17, 10));
  });

  test('a missing author name falls back to a readable label', () {
    final PostModel model = PostModel.fromJson(<String, dynamic>{
      'authorId': 'uid-1',
      'content': 'Hi',
    });
    expect(model.authorName, 'Community member');
  });

  test('converts to and from the domain entity', () {
    final Post post = Post(
      id: 'post-1',
      authorId: 'uid-1',
      authorName: 'Amr',
      content: 'Hi',
      createdAt: DateTime(2026, 12, 17),
    );
    expect(PostModel.fromEntity(post).toEntity().content, 'Hi');
  });
}
