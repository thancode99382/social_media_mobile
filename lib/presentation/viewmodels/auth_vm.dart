import 'package:flutter/foundation.dart';
import 'package:social_media_mobile/domain/entities/user.dart' as domain;
import 'package:social_media_mobile/domain/usecases/auth/login_usecase.dart';
import 'package:social_media_mobile/domain/usecases/auth/logout_usecase.dart';
import 'package:social_media_mobile/domain/usecases/auth/register_usecase.dart';
import 'package:social_media_mobile/core/storage/prefs_service.dart';

class AuthVM extends ChangeNotifier {
  final LoginUseCase loginUseCase;
  final RegisterUseCase registerUseCase;
  final LogoutUseCase logoutUseCase;
  final PrefsService _prefs = PrefsService();

  bool _loading = false;
  String? _error;
  domain.User? _currentUser;
  bool _isLoggedIn = false;

  bool get loading => _loading;
  String? get error => _error;
  domain.User? get currentUser => _currentUser;
  bool get isLoggedIn => _isLoggedIn;

  AuthVM({
    required this.loginUseCase,
    required this.registerUseCase,
    required this.logoutUseCase,
  });

  Future<void> init() async {
    _isLoggedIn = await _prefs.getIsLoggedIn();
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    _setLoading(true);
    try {
      await loginUseCase(email: email, password: password);
      _error = null;
      _isLoggedIn = true;
      await _prefs.setIsLoggedIn(true);
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> register(String email, String password, String username) async {
    _setLoading(true);

    try {
      final user = await registerUseCase(
          email: email, password: password, username: username);
      _currentUser = user;
      _error = null;
      _isLoggedIn = true;
      await _prefs.setIsLoggedIn(true);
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
      _isLoggedIn = false;
      await _prefs.clearIsLoggedIn();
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
