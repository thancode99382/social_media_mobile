import 'package:social_media_mobile/domain/entities/user.dart';

abstract class AuthRepository {
  Future<void> login({required String email, required String password});
  Future<User> register({
    required String email,
    required String password,
    required String username,
    required String bio,
  });
  Future<void> logout();
}
