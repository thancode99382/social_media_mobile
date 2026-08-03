import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:social_media_mobile/domain/entities/post.dart';
import 'package:social_media_mobile/domain/entities/user.dart';
import 'package:social_media_mobile/presentation/providers/post_provider.dart';
import 'package:social_media_mobile/presentation/views/tabs/profile/profile_tab.dart';

void main() {
  const loggedInUser = User(
    uid: 'u1',
    email: 'alice@example.com',
    username: 'Alice Cooper',
    photoUrl: 'https://example.com/alice.png',
  );

  final myPosts = [
    Post(
      postId: 'p1',
      userId: 'u1',
      username: 'Alice Cooper',
      content: 'My first post!',
      createdAt: DateTime(2026, 1, 1),
    ),
    Post(
      postId: 'p2',
      userId: 'u1',
      username: 'Alice Cooper',
      content: 'My second post!',
      createdAt: DateTime(2026, 1, 2),
    ),
  ];

  Future<void> pumpProfile(
    WidgetTester tester, {
    User? currentUser = loggedInUser,
    List<Post>? posts,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserProvider.overrideWith((ref) async => currentUser),
          userPostsStreamProvider.overrideWith(
            (ref, uid) => Stream.value(posts ?? []),
          ),
        ],
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          minTextAdapt: true,
          builder: (context, child) => const MaterialApp(
            home: Scaffold(body: ProfileTab()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the logged-in user\'s name and email', (tester) async {
    await pumpProfile(tester);

    expect(find.text('Alice Cooper'), findsOneWidget);
    expect(find.text('alice@example.com'), findsOneWidget);
  });

  testWidgets('shows only the logged-in user\'s published posts',
      (tester) async {
    await pumpProfile(tester, posts: myPosts);

    expect(find.text('My first post!'), findsOneWidget);
    expect(find.text('My second post!'), findsOneWidget);
    // Post count stat reflects only the user's own posts.
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('shows empty message when the user has no published posts',
      (tester) async {
    await pumpProfile(tester, posts: const []);

    expect(
      find.text('You haven\'t published any posts yet.'),
      findsOneWidget,
    );
  });

  testWidgets('does NOT show stale data for a different logged-in user',
      (tester) async {
    // A *different* user is now logged in — the profile must reflect them,
    // never the previously cached user.
    const otherUser = User(
      uid: 'u2',
      email: 'bob@example.com',
      username: 'Bob Wilson',
    );
    await pumpProfile(tester, currentUser: otherUser, posts: const []);

    expect(find.text('Bob Wilson'), findsOneWidget);
    expect(find.text('bob@example.com'), findsOneWidget);
    expect(find.text('Alice Cooper'), findsNothing);
  });
}
