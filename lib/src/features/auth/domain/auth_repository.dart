import 'package:hey_gestor_mobile_tracker/src/features/auth/domain/auth_user.dart';

abstract interface class AuthRepository {
  Future<AuthUser?> getCurrentUser();
  Future<AuthUser> login({required String email, required String password});
  Future<void> logout();
  Future<bool> hasValidSession();
}

