import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:social_media_mobile/domain/entities/comment.dart';

/// Firestore serialization for [Comment].
class CommentModel {
  final String commentId;
  final String postId;
  final String userId;
  final String username;
  final String? userPhotoUrl;
  final String content;
  final DateTime createdAt;

  const CommentModel({
    required this.commentId,
    required this.postId,
    required this.userId,
    required this.username,
    this.userPhotoUrl,
    required this.content,
    required this.createdAt,
  });

  factory CommentModel.fromMap(
    Map<String, dynamic> map, {
    required String commentId,
  }) {
    final ts = map['createdAt'];
    DateTime createdAt;
    if (ts is Timestamp) {
      createdAt = ts.toDate();
    } else {
      createdAt = DateTime.now();
    }

    return CommentModel(
      commentId: commentId,
      postId: map['postId'] ?? '',
      userId: map['userId'] ?? '',
      username: map['username'] ?? 'Unknown',
      userPhotoUrl: map['userPhotoUrl'] as String?,
      content: map['content'] ?? '',
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'postId': postId,
      'userId': userId,
      'username': username,
      if (userPhotoUrl != null) 'userPhotoUrl': userPhotoUrl,
      'content': content,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  Comment toEntity() => Comment(
        commentId: commentId,
        postId: postId,
        userId: userId,
        username: username,
        userPhotoUrl: userPhotoUrl,
        content: content,
        createdAt: createdAt,
      );
}
