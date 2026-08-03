import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:social_media_mobile/domain/entities/comment.dart';
import 'package:social_media_mobile/domain/entities/post.dart';
import 'package:social_media_mobile/domain/entities/user.dart';
import 'package:social_media_mobile/domain/repositories/post_repository.dart';
import 'package:social_media_mobile/presentation/providers/post_provider.dart';
import 'package:social_media_mobile/presentation/views/tabs/home/widgets/comments_sheet.dart';
import 'package:social_media_mobile/presentation/views/tabs/home/widgets/post_item.dart';

void main() {
  final basePost = Post(
    postId: 'p1',
    userId: 'u1',
    username: 'Alice Cooper',
    content: 'Hello from Zutto!',
    createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
    likeCount: 12,
    commentCount: 3,
  );

  Future<void> pumpPost(
    WidgetTester tester, {
    required Post post,
    User? currentUser,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          if (currentUser != null)
            currentUserProvider.overrideWith((ref) async => currentUser),
        ],
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          minTextAdapt: true,
          builder: (context, child) => MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: PostItem(post: post),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('renders post author, content and counts', (tester) async {
    await pumpPost(tester, post: basePost);

    expect(find.text('Alice Cooper'), findsOneWidget);
    expect(find.text('Hello from Zutto!'), findsOneWidget);
    expect(find.text('12'), findsOneWidget); // like count
    expect(find.text('3'), findsOneWidget); // comment count
    expect(find.text('Just now'), findsNothing); // uses timeAgo label
  });

  testWidgets('shows delete action only for own posts', (tester) async {
    final me = User(
      uid: 'u1',
      email: 'alice@example.com',
      username: 'Alice Cooper',
    );

    await pumpPost(
      tester,
      post: basePost,
      currentUser: me,
    );

    // Post belongs to the logged-in user -> delete icon is shown.
    expect(find.byIcon(Icons.delete_outline), findsOneWidget);
    expect(find.byIcon(Icons.more_horiz), findsNothing);
  });

  testWidgets('hides delete action for other users\' posts', (tester) async {
    final other = User(
      uid: 'u2',
      email: 'bob@example.com',
      username: 'Bob Wilson',
    );

    await pumpPost(
      tester,
      post: basePost,
      currentUser: other,
    );

    // Post belongs to someone else -> no delete icon, more menu instead.
    expect(find.byIcon(Icons.delete_outline), findsNothing);
    expect(find.byIcon(Icons.more_horiz), findsOneWidget);
  });

  testWidgets('tapping the like button toggles like via the repository',
      (tester) async {
    final repo = FakePostRepository();
    const me = User(uid: 'u2', email: 'b@c.com', username: 'Bob');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserProvider.overrideWith((ref) async => me),
          postRepositoryProvider.overrideWith((ref) => repo),
        ],
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          minTextAdapt: true,
          builder: (context, child) => MaterialApp(
            home: Scaffold(body: PostItem(post: basePost)),
          ),
        ),
      ),
    );
    await tester.pump();

    // Post is not liked by the current user -> heart outline.
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);

    await tester.tap(find.byIcon(Icons.favorite_border));
    await tester.pump();

    // The repository was asked to like the post.
    expect(repo.likedCalls, [('p1', true)]);
  });

  testWidgets('tapping the comment icon opens the comments sheet',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          postRepositoryProvider.overrideWith((ref) => FakePostRepository()),
          commentsStreamProvider.overrideWith(
            (ref, postId) => Stream.value(const []),
          ),
        ],
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          minTextAdapt: true,
          builder: (context, child) => MaterialApp(
            home: Scaffold(body: PostItem(post: basePost)),
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byIcon(Icons.chat_bubble_outline));
    await tester.pumpAndSettle();

    expect(find.byType(CommentsSheet), findsOneWidget);
    expect(find.text('Comments'), findsOneWidget);
  });
}

/// In-memory fake of [PostRepository] so the test does not hit Firestore.
class FakePostRepository implements PostRepository {
  final List<(String, bool)> likedCalls = [];

  @override
  Stream<List<Post>> watchPosts() => Stream.value(const []);

  @override
  Stream<List<Post>> watchUserPosts(String userId) => Stream.value(const []);

  @override
  Future<String> createPost({required String content, String? imageUrl}) async =>
      'new-post';

  @override
  Future<void> deletePost(String postId) async {}

  @override
  Future<void> toggleLike(String postId, {required bool isLiked}) async {
    likedCalls.add((postId, isLiked));
  }

  @override
  Stream<List<Comment>> watchComments(String postId) => Stream.value(const []);

  @override
  Future<void> addComment(String postId, {required String content}) async {}

  @override
  Future<User> fetchCurrentUser() async =>
      const User(uid: 'u2', email: 'b@c.com', username: 'Bob');
}
