import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hey_gestor_mobile_tracker/src/core/network/api_client.dart';
import 'package:hey_gestor_mobile_tracker/src/core/storage/secure_token_storage.dart';
import 'package:hey_gestor_mobile_tracker/src/features/auth/domain/auth_repository.dart';
import 'package:hey_gestor_mobile_tracker/src/features/auth/domain/auth_user.dart';
import 'package:hey_gestor_mobile_tracker/src/features/auth/infrastructure/auth_remote_datasource.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    AuthRemoteDataSource(ref.watch(apiClientProvider)),
    ref.watch(secureTokenStorageProvider),
  );
});

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote, this._storage);

  final AuthRemoteDataSource _remote;
  final SecureTokenStorage _storage;

  @override
  Future<AuthUser?> getCurrentUser() async {
    final token = await _storage.readToken();
    if (token == null || token.isEmpty) return null;
    return (await _remote.me()).toDomain();
  }

  @override
  Future<bool> hasValidSession() async {
    try {
      return await getCurrentUser() != null;
    } catch (_) {
      await _storage.clearToken();
      return false;
    }
  }

  @override
  Future<AuthUser> login({required String email, required String password}) async {
    final response = await _remote.login(email: email, password: password);
    await _storage.saveToken(response.token);
    return (await _remote.me()).toDomain();
  }

  @override
  Future<void> logout() async {
    try {
      await _remote.logout();
    } finally {
      await _storage.clearToken();
    }
  }
}

