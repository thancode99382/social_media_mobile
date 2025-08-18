import 'package:flutter/foundation.dart';
import 'package:social_media_mobile/domain/entities/user.dart' as domain;
import 'package:social_media_mobile/domain/usecases/auth/login_usecase.dart';
import 'package:social_media_mobile/domain/usecases/auth/logout_usecase.dart';
import 'package:social_media_mobile/domain/usecases/auth/register_usecase.dart';

class AuthVM extends ChangeNotifier {
  final LoginUseCase loginUseCase;
  final RegisterUseCase registerUseCase;
  final LogoutUseCase logoutUseCase;

  bool _loading = false;
  String? _error;
  domain.User? _currentUser;

  bool get loading => _loading;
  String? get error => _error;
  domain.User? get currentUser => _currentUser;

  AuthVM({
    required this.loginUseCase,
    required this.registerUseCase,
    required this.logoutUseCase,
  });

  Future<void> login(String email, String password) async {
    _setLoading(true);
    try {
      await loginUseCase(email: email, password: password);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> register(
      String email, String password, String username, String bio) async {
    _setLoading(true);

    try {
      final user = await registerUseCase(
          email: email, password: password, username: username, bio: bio);
      _currentUser = user;
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    _setLoading(true);
    try {
      await logoutUseCase();
      _currentUser = null;
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }
}
