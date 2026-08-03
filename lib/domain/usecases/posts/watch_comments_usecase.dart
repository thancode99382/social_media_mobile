import 'package:social_media_mobile/domain/entities/comment.dart';
import 'package:social_media_mobile/domain/repositories/post_repository.dart';

class WatchCommentsUseCase {
  final PostRepository repository;
  WatchCommentsUseCase(this.repository);

  Stream<List<Comment>> call(String postId) {
    return repository.watchComments(postId);
  }
}
