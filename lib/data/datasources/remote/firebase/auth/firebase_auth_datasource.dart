abstract class FirebaseAuthDatasource {
  Future<void> login({required String email, required String password});
  Future<void> register({required String email, required String password});
  Future<void> logout();
}

class FirebaseAuthDatasourceImpl implements FirebaseAuthDatasource {
  @override
  Future<void> login({required String email, required String password}) async {
    // TODO: Implement with Firebase Auth
    throw UnimplementedError('login not implemented');
  }

  @override
  Future<void> logout() async {
    // TODO: Implement with Firebase Auth
    throw UnimplementedError('logout not implemented');
  }

  @override
  Future<void> register(
      {required String email, required String password}) async {
    // TODO: Implement with Firebase Auth
    throw UnimplementedError('register not implemented');
  }
}
