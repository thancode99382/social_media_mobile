import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:social_media_mobile/domain/entities/post.dart';
import 'package:social_media_mobile/domain/usecases/posts/watch_posts_usecase.dart';
import 'package:social_media_mobile/domain/usecases/posts/watch_user_posts_usecase.dart';
import 'package:social_media_mobile/presentation/providers/post_provider.dart';

@GenerateNiceMocks([
  MockSpec<fb_auth.User>(),
  MockSpec<WatchPostsUseCase>(),
  MockSpec<WatchUserPostsUseCase>(),
])
import 'post_provider_test.mocks.dart';

void main() {
  // These tests exercise the REAL gating logic inside the stream providers:
  // they must not subscribe to Firestore until the auth state is resolved
  // (which avoids caching a premature PERMISSION_DENIED error).

  test('postsStreamProvider does not subscribe until auth is resolved',
      () async {
    final watchPosts = MockWatchPostsUseCase();
    when(watchPosts.call()).thenAnswer((_) => Stream.value(const <Post>[]));

    final container = ProviderContainer(
      overrides: [
        // Auth resolves to null (not signed in).
        authStateProvider.overrideWith((ref) => Stream.value(null)),
        watchPostsUseCaseProvider.overrideWith((ref) => watchPosts),
      ],
    );
    addTearDown(container.dispose);

    final state = await container.read(postsStreamProvider.future);
    expect(state, isEmpty);
    // The Firestore stream was never touched.
    verifyNever(watchPosts.call());
  });

  test('postsStreamProvider subscribes once an auth user is available',
      () async {
    final watchPosts = MockWatchPostsUseCase();
    when(watchPosts.call()).thenAnswer((_) => Stream.value(const <Post>[]));

    final controller = StreamController<fb_auth.User?>();
    addTearDown(controller.close);

    final container = ProviderContainer(
      overrides: [
        authStateProvider.overrideWith((ref) => controller.stream),
        watchPostsUseCaseProvider.overrideWith((ref) => watchPosts),
      ],
    );
    addTearDown(container.dispose);

    // No auth yet -> not subscribed (provider stays empty).
    final pending = container.read(postsStreamProvider.future);
    await Future<void>.delayed(Duration.zero);
    verifyNever(watchPosts.call());

    // A user signs in -> auth stream emits -> posts stream subscribes.
    controller.add(MockUser());
    await pending;
    verify(watchPosts.call()).called(1);
  });

  test('userPostsStreamProvider waits for auth before subscribing', () async {
    final watchUserPosts = MockWatchUserPostsUseCase();
    when(watchUserPosts.call('u1'))
        .thenAnswer((_) => Stream.value(const <Post>[]));

    final controller = StreamController<fb_auth.User?>();
    addTearDown(controller.close);

    final container = ProviderContainer(
      overrides: [
        authStateProvider.overrideWith((ref) => controller.stream),
        watchUserPostsUseCaseProvider.overrideWith((ref) => watchUserPosts),
      ],
    );
    addTearDown(container.dispose);

    final future = container.read(userPostsStreamProvider('u1').future);
    await Future<void>.delayed(Duration.zero);
    verifyNever(watchUserPosts.call('u1'));

    controller.add(MockUser());
    await future;
    verify(watchUserPosts.call('u1')).called(1);
  });
}
