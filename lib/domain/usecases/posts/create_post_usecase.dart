import 'package:social_media_mobile/domain/repositories/post_repository.dart';

class CreatePostUseCase {
  final PostRepository repository;
  CreatePostUseCase(this.repository);

  Future<String> call({required String content, String? imageUrl}) {
    return repository.createPost(content: content, imageUrl: imageUrl);
  }
}
