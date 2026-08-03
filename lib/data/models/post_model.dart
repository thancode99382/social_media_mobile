import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:social_media_mobile/domain/entities/post.dart';

/// Firestore serialization for [Post].
class PostModel {
  final String postId;
  final String userId;
  final String username;
  final String? userPhotoUrl;
  final String content;
  final String? imageUrl;
  final DateTime createdAt;
  final int likeCount;
  final List<String> likedBy;
  final int commentCount;

  const PostModel({
    required this.postId,
    required this.userId,
    required this.username,
    this.userPhotoUrl,
    required this.content,
    this.imageUrl,
    required this.createdAt,
    this.likeCount = 0,
    this.likedBy = const [],
    this.commentCount = 0,
  });

  factory PostModel.fromMap(Map<String, dynamic> map, {required String postId}) {
    final ts = map['createdAt'];
    DateTime createdAt;
    if (ts is Timestamp) {
      createdAt = ts.toDate();
    } else {
      // Fallback when the server timestamp hasn't resolved yet.
      createdAt = DateTime.now();
    }

    return PostModel(
      postId: postId,
      userId: map['userId'] ?? '',
      username: map['username'] ?? 'Unknown',
      userPhotoUrl: map['userPhotoUrl'] as String?,
      content: map['content'] ?? '',
      imageUrl: map['imageUrl'] as String?,
      createdAt: createdAt,
      likeCount: (map['likeCount'] as num?)?.toInt() ?? 0,
      likedBy: (map['likedBy'] as List?)?.cast<String>() ?? const [],
      commentCount: (map['commentCount'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'postId': postId,
      'userId': userId,
      'username': username,
      if (userPhotoUrl != null) 'userPhotoUrl': userPhotoUrl,
      'content': content,
      if (imageUrl != null) 'imageUrl': imageUrl,
      'createdAt': Timestamp.fromDate(createdAt),
      'likeCount': likeCount,
      'likedBy': likedBy,
      'commentCount': commentCount,
    };
  }

  Post toEntity() => Post(
        postId: postId,
        userId: userId,
        username: username,
        userPhotoUrl: userPhotoUrl,
        content: content,
        imageUrl: imageUrl,
        createdAt: createdAt,
        likeCount: likeCount,
        likedBy: likedBy,
        commentCount: commentCount,
      );
}
