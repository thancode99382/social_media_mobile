import 'package:social_media_mobile/domain/entities/comment.dart';
import 'package:social_media_mobile/domain/entities/post.dart';
import 'package:social_media_mobile/domain/entities/user.dart';

/// Repository contract for social posts and comments.
abstract class PostRepository {
  /// Streams all published posts, newest first.
  Stream<List<Post>> watchPosts();

  /// Streams only the posts published by [userId], newest first.
  Stream<List<Post>> watchUserPosts(String userId);

  /// Publishes a new post and returns its id.
  Future<String> createPost({required String content, String? imageUrl});

  /// Removes a post (only the owner may delete it).
  Future<void> deletePost(String postId);

  /// Likes or unlikes a post for the current user.
  Future<void> toggleLike(String postId, {required bool isLiked});

  /// Streams the comments of a post, oldest first.
  Stream<List<Comment>> watchComments(String postId);

  /// Adds a comment to a post.
  Future<void> addComment(String postId, {required String content});

  /// Fetches the currently logged-in user's profile.
  Future<User> fetchCurrentUser();
}
