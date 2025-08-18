import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:social_media_mobile/data/datasources/remote/firebase/auth/firebase_auth_datasource.dart';
import 'package:social_media_mobile/data/repositories/auth_repository_impl.dart';
import 'package:social_media_mobile/domain/repositories/auth_repository.dart';
import 'package:social_media_mobile/domain/usecases/auth/login_usecase.dart';
import 'package:social_media_mobile/domain/usecases/auth/logout_usecase.dart';
import 'package:social_media_mobile/domain/usecases/auth/register_usecase.dart';
import 'package:social_media_mobile/presentation/viewmodels/auth_vm.dart';

final authDatasourceProvider = Provider<FirebaseAuthDatasource>((ref) {
  return FirebaseAuthDatasourceImpl();
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final ds = ref.watch(authDatasourceProvider);
  return AuthRepositoryImpl(authDatasource: ds);
});

final loginUseCaseProvider = Provider<LoginUseCase>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return LoginUseCase(repo);
});

final registerUseCaseProvider = Provider<RegisterUseCase>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return RegisterUseCase(repo);
});

final logoutUseCaseProvider = Provider<LogoutUseCase>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return LogoutUseCase(repo);
});

final authVMProvider = ChangeNotifierProvider<AuthVM>((ref) {
  return AuthVM(
    loginUseCase: ref.watch(loginUseCaseProvider),
    registerUseCase: ref.watch(registerUseCaseProvider),
    logoutUseCase: ref.watch(logoutUseCaseProvider),
  );
});
