import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hey_gestor_mobile_tracker/src/features/auth/domain/auth_repository.dart';
import 'package:hey_gestor_mobile_tracker/src/features/auth/domain/auth_user.dart';
import 'package:hey_gestor_mobile_tracker/src/features/auth/application/auth_use_cases.dart';
import 'package:hey_gestor_mobile_tracker/src/features/auth/infrastructure/auth_repository_impl.dart';

final authControllerProvider =
    AsyncNotifierProvider<AuthController, AuthUser?>(AuthController.new);

class AuthController extends AsyncNotifier<AuthUser?> {
  AuthRepository get _repository => ref.read(authRepositoryProvider);
  LoginUseCase get _login => LoginUseCase(_repository);
  GetCurrentUserUseCase get _me => GetCurrentUserUseCase(_repository);
  LogoutUseCase get _logout => LogoutUseCase(_repository);

  @override
  Future<AuthUser?> build() => _me();

  Future<void> login({required String email, required String password}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _login(email: email, password: password),
    );
  }

  Future<void> logout() async {
    state = const AsyncLoading();
    await _logout();
    state = const AsyncData(null);
  }
}
