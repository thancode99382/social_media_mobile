import 'package:social_media_mobile/domain/repositories/post_repository.dart';

class AddCommentUseCase {
  final PostRepository repository;
  AddCommentUseCase(this.repository);

  Future<void> call(String postId, {required String content}) {
    return repository.addComment(postId, content: content);
  }
}
