import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:social_media_mobile/data/datasources/remote/firebase/firestore/firestore_datasource.dart';
import 'package:social_media_mobile/data/repositories/post_repository_impl.dart';
import 'package:social_media_mobile/domain/entities/comment.dart';
import 'package:social_media_mobile/domain/entities/post.dart';
import 'package:social_media_mobile/domain/entities/user.dart';
import 'package:social_media_mobile/domain/repositories/post_repository.dart';
import 'package:social_media_mobile/domain/usecases/posts/add_comment_usecase.dart';
import 'package:social_media_mobile/domain/usecases/posts/create_post_usecase.dart';
import 'package:social_media_mobile/domain/usecases/posts/delete_post_usecase.dart';
import 'package:social_media_mobile/domain/usecases/posts/fetch_current_user_usecase.dart';
import 'package:social_media_mobile/domain/usecases/posts/toggle_like_usecase.dart';
import 'package:social_media_mobile/domain/usecases/posts/watch_comments_usecase.dart';
import 'package:social_media_mobile/domain/usecases/posts/watch_posts_usecase.dart';
import 'package:social_media_mobile/domain/usecases/posts/watch_user_posts_usecase.dart';
import 'package:social_media_mobile/presentation/viewmodels/post_vm.dart';

// --- Data wiring -----------------------------------------------------------

final firestoreDatasourceProvider = Provider<FirestoreDatasource>((ref) {
  return FirestoreDatasourceImpl();
});

final postRepositoryProvider = Provider<PostRepository>((ref) {
  return PostRepositoryImpl(datasource: ref.watch(firestoreDatasourceProvider));
});

// --- Use cases -------------------------------------------------------------

final createPostUseCaseProvider = Provider<CreatePostUseCase>((ref) {
  return CreatePostUseCase(ref.watch(postRepositoryProvider));
});

final deletePostUseCaseProvider = Provider<DeletePostUseCase>((ref) {
  return DeletePostUseCase(ref.watch(postRepositoryProvider));
});

final toggleLikeUseCaseProvider = Provider<ToggleLikeUseCase>((ref) {
  return ToggleLikeUseCase(ref.watch(postRepositoryProvider));
});

final addCommentUseCaseProvider = Provider<AddCommentUseCase>((ref) {
  return AddCommentUseCase(ref.watch(postRepositoryProvider));
});

final watchPostsUseCaseProvider = Provider<WatchPostsUseCase>((ref) {
  return WatchPostsUseCase(ref.watch(postRepositoryProvider));
});

final watchUserPostsUseCaseProvider = Provider<WatchUserPostsUseCase>((ref) {
  return WatchUserPostsUseCase(ref.watch(postRepositoryProvider));
});

final watchCommentsUseCaseProvider = Provider<WatchCommentsUseCase>((ref) {
  return WatchCommentsUseCase(ref.watch(postRepositoryProvider));
});

final fetchCurrentUserUseCaseProvider = Provider<FetchCurrentUserUseCase>((ref) {
  return FetchCurrentUserUseCase(ref.watch(postRepositoryProvider));
});

// --- ViewModel -------------------------------------------------------------

final postVMProvider = ChangeNotifierProvider<PostVM>((ref) {
  return PostVM(
    createPostUseCase: ref.watch(createPostUseCaseProvider),
    deletePostUseCase: ref.watch(deletePostUseCaseProvider),
    toggleLikeUseCase: ref.watch(toggleLikeUseCaseProvider),
    addCommentUseCase: ref.watch(addCommentUseCaseProvider),
  );
});

// --- Reactive streams ------------------------------------------------------

/// Real-time stream of all published posts (home feed).
///
/// Waits for the Firebase Auth state to resolve before subscribing to
/// Firestore. Subscribing too early (e.g. right after login) can cause
/// Firestore to emit a PERMISSION_DENIED error which a StreamProvider
/// caches permanently, forcing the user to hit Retry. Gating on auth
/// avoids that, and automatically re-subscribes when the user changes.
final postsStreamProvider = StreamProvider<List<Post>>((ref) async* {
  final authUser = await ref.watch(authStateProvider.future);
  if (authUser == null) {
    yield const <Post>[];
    return;
  }
  yield* ref.watch(watchPostsUseCaseProvider).call();
});

/// Real-time stream of posts published by a specific user (profile).
///
/// Gated on the auth state for the same reason as [postsStreamProvider].
final userPostsStreamProvider =
    StreamProvider.family<List<Post>, String>((ref, userId) async* {
  final authUser = await ref.watch(authStateProvider.future);
  if (authUser == null) {
    yield const <Post>[];
    return;
  }
  yield* ref.watch(watchUserPostsUseCaseProvider).call(userId);
});

/// Real-time stream of comments for a given post.
final commentsStreamProvider =
    StreamProvider.family<List<Comment>, String>((ref, postId) {
  return ref.watch(watchCommentsUseCaseProvider).call(postId);
});

/// The currently logged-in user's profile.
///
/// Watches the Firebase Auth state so that when the signed-in user changes
/// (login/logout/switch account), the profile is re-fetched from Firestore
/// instead of serving a stale cached user.
final currentUserProvider = FutureProvider<User?>((ref) async {
  // Rebuild whenever the auth state changes.
  final authUser = await ref.watch(authStateProvider.future);
  if (authUser == null) return null;
  return ref.watch(fetchCurrentUserUseCaseProvider).call();
});

/// Streams the current Firebase Auth account (or null when signed out).
final authStateProvider = StreamProvider<fb_auth.User?>((ref) {
  return fb_auth.FirebaseAuth.instance.authStateChanges();
});
