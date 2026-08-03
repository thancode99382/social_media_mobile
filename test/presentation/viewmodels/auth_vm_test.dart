import 'package:flutter_test/flutter_test.dart';
import 'package:social_media_mobile/core/errors/exceptions.dart';
import 'package:social_media_mobile/domain/entities/user.dart';
import 'package:social_media_mobile/domain/repositories/auth_repository.dart';
import 'package:social_media_mobile/domain/usecases/auth/login_usecase.dart';
import 'package:social_media_mobile/domain/usecases/auth/logout_usecase.dart';
import 'package:social_media_mobile/domain/usecases/auth/register_usecase.dart';
import 'package:social_media_mobile/presentation/viewmodels/auth_vm.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// In-memory fake of [AuthRepository] to drive [AuthVM] without Firebase.
class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({this.loginError, this.registerError});

  final Object? loginError;
  final Object? registerError;

  @override
  Future<void> login({required String email, required String password}) async {
    if (loginError != null) throw loginError!;
  }

  @override
  Future<User> register({
    required String email,
    required String password,
    required String username,
  }) async {
    if (registerError != null) throw registerError!;
    return User(uid: 'u1', email: email, username: username);
  }

  @override
  Future<void> logout() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  AuthVM buildVM({Object? loginError, Object? registerError}) {
    final repo = _FakeAuthRepository(
      loginError: loginError,
      registerError: registerError,
    );
    return AuthVM(
      loginUseCase: LoginUseCase(repo),
      registerUseCase: RegisterUseCase(repo),
      logoutUseCase: LogoutUseCase(repo),
    );
  }

  group('AuthVM', () {
    test('init() restores persisted login state', () async {
      SharedPreferences.setMockInitialValues({'is_logged_in': true});
      final vm = buildVM();

      expect(vm.isLoggedIn, isFalse);
      await vm.init();
      expect(vm.isLoggedIn, isTrue);
    });

    test('login() marks user as logged in on success', () async {
      final vm = buildVM();

      await vm.login('a@b.com', 'password123');

      expect(vm.isLoggedIn, isTrue);
      expect(vm.error, isNull);
      expect(vm.loading, isFalse);
    });

    test('login() surfaces the error and stays logged out on failure',
        () async {
      final vm = buildVM(
        loginError: const AppException(
            code: 'wrong_password', message: 'Incorrect password.'),
      );

      await vm.login('a@b.com', 'wrong');

      expect(vm.isLoggedIn, isFalse);
      expect(vm.error, contains('Incorrect password'));
      expect(vm.loading, isFalse);
    });

    test('register() auto-logs-in and stores the current user', () async {
      final vm = buildVM();

      await vm.register('a@b.com', 'password123', 'Alice');

      expect(vm.isLoggedIn, isTrue);
      expect(vm.currentUser, isNotNull);
      expect(vm.currentUser!.username, 'Alice');
      expect(vm.currentUser!.email, 'a@b.com');
      expect(vm.error, isNull);
    });

    test('register() surfaces the error and stays logged out on failure',
        () async {
      final vm = buildVM(
        registerError: const AppException(
            code: 'email_in_use', message: 'Email already in use.'),
      );

      await vm.register('a@b.com', 'password123', 'Alice');

      expect(vm.isLoggedIn, isFalse);
      expect(vm.currentUser, isNull);
      expect(vm.error, contains('Email already in use'));
    });

    test('logout() clears user and login state', () async {
      final vm = buildVM();
      await vm.register('a@b.com', 'password123', 'Alice');
      expect(vm.isLoggedIn, isTrue);

      await vm.logout();

      expect(vm.isLoggedIn, isFalse);
      expect(vm.currentUser, isNull);
    });
  });
}
