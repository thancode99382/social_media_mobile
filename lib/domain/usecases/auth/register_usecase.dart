import 'package:social_media_mobile/domain/entities/user.dart';
import 'package:social_media_mobile/domain/repositories/auth_repository.dart';

class RegisterUseCase {
  final AuthRepository repository;
  RegisterUseCase(this.repository);

  Future<User> call({
    required String email,
    required String password,
    required String username,
    required String bio,
  }) {
    return repository.register(
      email: email,
      password: password,
      username: username,
      bio: bio,
    );
  }
}
