import 'package:hey_gestor_mobile_tracker/src/core/network/api_client.dart';
import 'package:hey_gestor_mobile_tracker/src/features/auth/infrastructure/auth_dtos.dart';

class AuthRemoteDataSource {
  const AuthRemoteDataSource(this._client);

  final ApiClient _client;

  Future<LoginResponseDto> login({
    required String email,
    required String password,
  }) async {
    final response = await _client.dio.post<Map<String, dynamic>>(
      '/auth/login',
      data: {'email': email, 'password': password},
    );
    return LoginResponseDto.fromJson(response.data ?? <String, dynamic>{});
  }

  Future<AuthUserDto> me() async {
    final response = await _client.dio.get<Map<String, dynamic>>('/me');
    final payload = response.data?['data'];
    final json = payload is Map<String, dynamic> ? payload : (response.data ?? <String, dynamic>{});
    return AuthUserDto.fromJson(json);
  }

  Future<void> logout() async {
    await _client.dio.post<void>('/auth/logout');
  }
}

