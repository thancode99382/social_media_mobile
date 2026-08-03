import 'package:flutter/foundation.dart';
import 'package:social_media_mobile/domain/usecases/posts/add_comment_usecase.dart';
import 'package:social_media_mobile/domain/usecases/posts/create_post_usecase.dart';
import 'package:social_media_mobile/domain/usecases/posts/delete_post_usecase.dart';
import 'package:social_media_mobile/domain/usecases/posts/toggle_like_usecase.dart';

/// Manages post creation, deletion, likes and comments.
///
/// Reads/writes trigger the Firestore streams (e.g. [postsStreamProvider]),
/// which automatically update the UI in real time.
class PostVM extends ChangeNotifier {
  final CreatePostUseCase createPostUseCase;
  final DeletePostUseCase deletePostUseCase;
  final ToggleLikeUseCase toggleLikeUseCase;
  final AddCommentUseCase addCommentUseCase;

  bool _isPosting = false;
  bool _isDeleting = false;
  bool _isCommenting = false;
  String? _error;

  PostVM({
    required this.createPostUseCase,
    required this.deletePostUseCase,
    required this.toggleLikeUseCase,
    required this.addCommentUseCase,
  });

  bool get isPosting => _isPosting;
  bool get isDeleting => _isDeleting;
  bool get isCommenting => _isCommenting;
  String? get error => _error;

  /// Publishes a new post. Returns `true` on success.
  Future<bool> createPost({required String content, String? imageUrl}) async {
    _isPosting = true;
    _error = null;
    notifyListeners();
    try {
      await createPostUseCase(content: content, imageUrl: imageUrl);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isPosting = false;
      notifyListeners();
    }
  }

  /// Deletes a post. Returns `true` on success.
  Future<bool> deletePost(String postId) async {
    _isDeleting = true;
    _error = null;
    notifyListeners();
    try {
      await deletePostUseCase(postId);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isDeleting = false;
      notifyListeners();
    }
  }

  /// Likes or unlikes a post. Returns `true` on success.
  Future<bool> toggleLike(String postId, {required bool isLiked}) async {
    _error = null;
    notifyListeners();
    try {
      await toggleLikeUseCase(postId, isLiked: isLiked);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  /// Adds a comment to a post. Returns `true` on success.
  Future<bool> addComment(String postId, {required String content}) async {
    _isCommenting = true;
    _error = null;
    notifyListeners();
    try {
      await addCommentUseCase(postId, content: content);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isCommenting = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
