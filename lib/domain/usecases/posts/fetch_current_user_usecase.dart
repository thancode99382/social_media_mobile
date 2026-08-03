import 'package:social_media_mobile/domain/entities/user.dart';
import 'package:social_media_mobile/domain/repositories/post_repository.dart';

class FetchCurrentUserUseCase {
  final PostRepository repository;
  FetchCurrentUserUseCase(this.repository);

  Future<User> call() {
    return repository.fetchCurrentUser();
  }
}
