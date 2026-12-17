import '../../domain/entities/post.dart';

/// The post document as Firestore stores it, with the JSON factories the brief
/// asks every model to have.
class PostModel {
  const PostModel({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.content,
    required this.createdAt,
  });

  final String id;
  final String authorId;
  final String authorName;
  final String content;
  final DateTime createdAt;

  factory PostModel.fromJson(Map<String, dynamic> json, {String? id}) {
    final Object? created = json['createdAt'];
    return PostModel(
      id: id ?? json['id'] as String? ?? '',
      authorId: json['authorId'] as String? ?? '',
      authorName: json['authorName'] as String? ?? 'Community member',
      content: json['content'] as String? ?? '',
      createdAt: created is String
          ? DateTime.tryParse(created) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'authorId': authorId,
      'authorName': authorName,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  Post toEntity() {
    return Post(
      id: id,
      authorId: authorId,
      authorName: authorName,
      content: content,
      createdAt: createdAt,
    );
  }

  static PostModel fromEntity(Post post) {
    return PostModel(
      id: post.id,
      authorId: post.authorId,
      authorName: post.authorName,
      content: post.content,
      createdAt: post.createdAt,
    );
  }
}
