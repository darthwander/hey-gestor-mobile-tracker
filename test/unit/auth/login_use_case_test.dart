import 'package:flutter_test/flutter_test.dart';
import 'package:hey_gestor_mobile_tracker/src/features/auth/application/auth_use_cases.dart';
import 'package:hey_gestor_mobile_tracker/src/features/auth/domain/auth_repository.dart';
import 'package:hey_gestor_mobile_tracker/src/features/auth/domain/auth_user.dart';

void main() {
  test('LoginUseCase delegates login to repository', () async {
    final repository = _FakeAuthRepository();
    final useCase = LoginUseCase(repository);

    final user = await useCase(email: 'test@example.com', password: '123456');

    expect(user.email, 'test@example.com');
    expect(repository.lastEmail, 'test@example.com');
    expect(repository.lastPassword, '123456');
  });
}

class _FakeAuthRepository implements AuthRepository {
  String? lastEmail;
  String? lastPassword;

  @override
  Future<AuthUser?> getCurrentUser() async => null;

  @override
  Future<bool> hasValidSession() async => true;

  @override
  Future<AuthUser> login({required String email, required String password}) async {
    lastEmail = email;
    lastPassword = password;
    return AuthUser(id: 1, email: email, name: 'Tester');
  }

  @override
  Future<void> logout() async {}
}

