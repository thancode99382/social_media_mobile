import 'package:social_media_mobile/domain/entities/post.dart';
import 'package:social_media_mobile/domain/repositories/post_repository.dart';

class WatchUserPostsUseCase {
  final PostRepository repository;
  WatchUserPostsUseCase(this.repository);

  Stream<List<Post>> call(String userId) {
    return repository.watchUserPosts(userId);
  }
}
