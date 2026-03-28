import 'package:hey_gestor_mobile_tracker/src/features/auth/domain/auth_user.dart';

class LoginResponseDto {
  const LoginResponseDto({required this.token});

  factory LoginResponseDto.fromJson(Map<String, dynamic> json) {
    return LoginResponseDto(
      token: (json['token'] ?? json['access_token'] ?? json['data']?['token'] ?? '') as String,
    );
  }

  final String token;
}

class AuthUserDto {
  const AuthUserDto({
    required this.id,
    required this.email,
    required this.name,
  });

  factory AuthUserDto.fromJson(Map<String, dynamic> json) {
    return AuthUserDto(
      id: (json['id'] ?? 0) as int,
      email: (json['email'] ?? '') as String,
      name: (json['name'] ?? json['full_name'] ?? json['email'] ?? '') as String,
    );
  }

  final int id;
  final String email;
  final String name;

  AuthUser toDomain() => AuthUser(id: id, email: email, name: name);
}

