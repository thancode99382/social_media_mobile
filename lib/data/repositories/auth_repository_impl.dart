import 'package:social_media_mobile/domain/entities/user.dart' as domain;
import 'package:social_media_mobile/domain/repositories/auth_repository.dart';
import 'package:social_media_mobile/data/datasources/remote/firebase/auth/firebase_auth_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuthDatasource authDatasource;

  AuthRepositoryImpl({required this.authDatasource});

  @override
  Future<void> login({required String email, required String password}) async {
    await authDatasource.login(email: email, password: password);
  }

  @override
  Future<void> logout() async {
    await authDatasource.logout();
  }

  @override
  Future<domain.User> register({
    required String email,
    required String password,
    required String username,
    required String bio,
  }) async {
    final model = await authDatasource.register(
      email: email,
      password: password,
      username: username,
      bio: bio,
    );
    return model.toEntity();
  }
}
