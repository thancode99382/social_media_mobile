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
  Future<void> register(
      {required String email, required String password}) async {
    await authDatasource.register(email: email, password: password);
  }
}
