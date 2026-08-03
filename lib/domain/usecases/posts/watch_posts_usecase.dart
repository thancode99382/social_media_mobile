import 'package:social_media_mobile/domain/entities/post.dart';
import 'package:social_media_mobile/domain/repositories/post_repository.dart';

class WatchPostsUseCase {
  final PostRepository repository;
  WatchPostsUseCase(this.repository);

  Stream<List<Post>> call() {
    return repository.watchPosts();
  }
}
