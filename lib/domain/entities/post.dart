/// Domain entity representing a social media post.
class Post {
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

  const Post({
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

  bool isLikedBy(String uid) => likedBy.contains(uid);

  Post copyWith({
    String? postId,
    String? userId,
    String? username,
    String? userPhotoUrl,
    String? content,
    String? imageUrl,
    DateTime? createdAt,
    int? likeCount,
    List<String>? likedBy,
    int? commentCount,
  }) =>
      Post(
        postId: postId ?? this.postId,
        userId: userId ?? this.userId,
        username: username ?? this.username,
        userPhotoUrl: userPhotoUrl ?? this.userPhotoUrl,
        content: content ?? this.content,
        imageUrl: imageUrl ?? this.imageUrl,
        createdAt: createdAt ?? this.createdAt,
        likeCount: likeCount ?? this.likeCount,
        likedBy: likedBy ?? this.likedBy,
        commentCount: commentCount ?? this.commentCount,
      );
}
