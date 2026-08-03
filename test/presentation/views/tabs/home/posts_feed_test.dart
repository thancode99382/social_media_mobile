import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:social_media_mobile/domain/entities/post.dart';
import 'package:social_media_mobile/presentation/providers/post_provider.dart';
import 'package:social_media_mobile/presentation/views/tabs/home/posts_feed.dart';

void main() {
  final posts = [
    Post(
      postId: 'p1',
      userId: 'u1',
      username: 'Alice Cooper',
      content: 'Hello from the feed!',
      createdAt: DateTime(2026, 1, 1),
    ),
    Post(
      postId: 'p2',
      userId: 'u2',
      username: 'Bob Wilson',
      content: 'Second post in feed.',
      createdAt: DateTime(2026, 1, 2),
    ),
  ];

  Future<void> pumpFeed(
    WidgetTester tester, {
    List<Post>? streamPosts,
    bool error = false,
  }) async {
    final postsOverride = error
        ? Stream<List<Post>>.error(Exception('boom'))
        : Stream.value(streamPosts ?? posts);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          postsStreamProvider.overrideWith((ref) => postsOverride),
        ],
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          minTextAdapt: true,
          builder: (context, child) => const MaterialApp(
            home: Scaffold(body: PostsFeed()),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('renders posts from the stream', (tester) async {
    await pumpFeed(tester);

    expect(find.text('Hello from the feed!'), findsOneWidget);
    expect(find.text('Second post in feed.'), findsOneWidget);
    expect(find.text('Alice Cooper'), findsOneWidget);
    expect(find.text('Bob Wilson'), findsOneWidget);
  });

  testWidgets('shows empty state when there are no posts', (tester) async {
    await pumpFeed(tester, streamPosts: const []);

    expect(
      find.text('No posts yet. Be the first to share something!'),
      findsOneWidget,
    );
  });

  testWidgets('shows error state with a retry button on failure',
      (tester) async {
    await pumpFeed(tester, error: true);

    expect(find.text('Failed to load posts'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
}
