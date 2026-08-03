import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:social_media_mobile/core/errors/error_handler.dart';
import 'package:social_media_mobile/core/errors/exceptions.dart';
import 'package:social_media_mobile/data/models/comment_model.dart';
import 'package:social_media_mobile/data/models/post_model.dart';
import 'package:social_media_mobile/data/models/user_model.dart';

/// Contract for all Firestore-backed social data (posts + comments).
abstract class FirestoreDatasource {
  /// Streams all published posts, newest first.
  Stream<List<PostModel>> watchPosts();

  /// Streams posts published by [userId], newest first.
  Stream<List<PostModel>> watchUserPosts(String userId);

  /// Publishes a new post and returns its id.
  Future<String> createPost({required String content, String? imageUrl});

  /// Removes a post (owner only).
  Future<void> deletePost(String postId);

  /// Likes or unlikes a post for the current user.
  Future<void> toggleLike(String postId, {required bool isLiked});

  /// Streams comments of a post, oldest first.
  Stream<List<CommentModel>> watchComments(String postId);

  /// Adds a comment to a post.
  Future<void> addComment(String postId, {required String content});

  /// Fetches the currently logged-in user's profile.
  Future<UserModel> fetchCurrentUser();
}

class FirestoreDatasourceImpl implements FirestoreDatasource {
  final FirebaseFirestore _firestore;
  final fb_auth.FirebaseAuth _auth;

  FirestoreDatasourceImpl({
    FirebaseFirestore? firestore,
    fb_auth.FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? fb_auth.FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _posts =>
      _firestore.collection('posts');

  /// Resolves the current user's uid, throwing if not authenticated.
  String get _currentUid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw const AppException(
        code: 'not_authenticated',
        message: 'You must be signed in to do that.',
      );
    }
    return uid;
  }

  /// Loads the current user's profile from the `users` collection,
  /// falling back to Auth account info when the doc is missing.
  Future<UserModel> _loadCurrentUser() async {
    final uid = _currentUid;
    final fbUser = _auth.currentUser;

    final doc = await _firestore.collection('users').doc(uid).get();
    if (doc.exists && doc.data() != null) {
      return UserModel.fromMap(doc.data()!, uid: uid);
    }

    // Fallback built from the Auth account.
    final email = fbUser?.email ?? '';
    return UserModel(
      uid: uid,
      email: email,
      username: fbUser?.displayName ?? _usernameFromEmail(email),
      photoUrl: fbUser?.photoURL,
      createdAt: DateTime.now(),
    );
  }

  String _usernameFromEmail(String email) {
    if (email.isEmpty) return 'User';
    return email.split('@').first;
  }

  @override
  Stream<List<PostModel>> watchPosts() {
    return _posts
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => PostModel.fromMap(doc.data(), postId: doc.id))
            .toList());
  }

  @override
  Stream<List<PostModel>> watchUserPosts(String userId) {
    // NOTE: no server-side `orderBy` here — combining `where(userId)`
    // with `orderBy(createdAt)` requires a composite index in Firestore.
    // We filter by author and sort client-side instead, so the profile
    // works without any extra index deployment.
    return _posts
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map((doc) => PostModel.fromMap(doc.data(), postId: doc.id))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  @override
  Future<String> createPost({required String content, String? imageUrl}) async {
    try {
      final user = await _loadCurrentUser();
      final docRef = _posts.doc();

      await docRef.set({
        'postId': docRef.id,
        'userId': user.uid,
        'username': user.username,
        if (user.photoUrl != null) 'userPhotoUrl': user.photoUrl,
        'content': content,
        if (imageUrl != null && imageUrl.isNotEmpty) 'imageUrl': imageUrl,
        'createdAt': FieldValue.serverTimestamp(),
        'likeCount': 0,
        'likedBy': <String>[],
        'commentCount': 0,
      });

      return docRef.id;
    } on FirebaseException catch (e) {
      throw ErrorHandler.fromFirestore(e);
    } catch (e, st) {
      throw ErrorHandler.unknown(e, st);
    }
  }

  @override
  Future<void> deletePost(String postId) async {
    try {
      final uid = _currentUid;
      final doc = await _posts.doc(postId).get();
      final data = doc.data();

      // Only the owner may delete their post.
      if (data == null || data['userId'] != uid) {
        throw const AppException(
          code: 'forbidden',
          message: 'You can only delete your own posts.',
        );
      }

      // Delete the comments subcollection first, then the post.
      final comments = await _posts.doc(postId).collection('comments').get();
      for (final c in comments.docs) {
        await c.reference.delete();
      }
      await _posts.doc(postId).delete();
    } on FirebaseException catch (e) {
      throw ErrorHandler.fromFirestore(e);
    } catch (e, st) {
      throw ErrorHandler.unknown(e, st);
    }
  }

  @override
  Future<void> toggleLike(String postId, {required bool isLiked}) async {
    try {
      final uid = _currentUid;
      final docRef = _posts.doc(postId);

      await docRef.update({
        'likedBy': isLiked
            ? FieldValue.arrayUnion([uid])
            : FieldValue.arrayRemove([uid]),
        'likeCount': FieldValue.increment(isLiked ? 1 : -1),
      });
    } on FirebaseException catch (e) {
      throw ErrorHandler.fromFirestore(e);
    } catch (e, st) {
      throw ErrorHandler.unknown(e, st);
    }
  }

  @override
  Stream<List<CommentModel>> watchComments(String postId) {
    return _posts
        .doc(postId)
        .collection('comments')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => CommentModel.fromMap(doc.data(), commentId: doc.id))
            .toList());
  }

  @override
  Future<void> addComment(String postId, {required String content}) async {
    try {
      final user = await _loadCurrentUser();
      final commentRef =
          _posts.doc(postId).collection('comments').doc();

      await commentRef.set({
        'commentId': commentRef.id,
        'postId': postId,
        'userId': user.uid,
        'username': user.username,
        if (user.photoUrl != null) 'userPhotoUrl': user.photoUrl,
        'content': content,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Keep the post's comment count in sync.
      await _posts.doc(postId).update({
        'commentCount': FieldValue.increment(1),
      });
    } on FirebaseException catch (e) {
      throw ErrorHandler.fromFirestore(e);
    } catch (e, st) {
      throw ErrorHandler.unknown(e, st);
    }
  }

  @override
  Future<UserModel> fetchCurrentUser() => _loadCurrentUser();
}
