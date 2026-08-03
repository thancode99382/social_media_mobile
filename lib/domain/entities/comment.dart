/// Domain entity representing a comment on a post.
class Comment {
  final String commentId;
  final String postId;
  final String userId;
  final String username;
  final String? userPhotoUrl;
  final String content;
  final DateTime createdAt;

  const Comment({
    required this.commentId,
    required this.postId,
    required this.userId,
    required this.username,
    this.userPhotoUrl,
    required this.content,
    required this.createdAt,
  });
}
