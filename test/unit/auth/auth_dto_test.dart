import 'package:flutter_test/flutter_test.dart';
import 'package:hey_gestor_mobile_tracker/src/features/auth/infrastructure/auth_dtos.dart';

void main() {
  test('AuthUserDto parses fallback name fields', () {
    final dto = AuthUserDto.fromJson({
      'id': 9,
      'email': 'team@example.com',
      'full_name': 'Equipe HeyGestor',
    });

    final user = dto.toDomain();

    expect(user.id, 9);
    expect(user.email, 'team@example.com');
    expect(user.name, 'Equipe HeyGestor');
  });
}

