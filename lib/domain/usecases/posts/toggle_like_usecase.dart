import 'package:social_media_mobile/domain/repositories/post_repository.dart';

class ToggleLikeUseCase {
  final PostRepository repository;
  ToggleLikeUseCase(this.repository);

  Future<void> call(String postId, {required bool isLiked}) {
    return repository.toggleLike(postId, isLiked: isLiked);
  }
}
