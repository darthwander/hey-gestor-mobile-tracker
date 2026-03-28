class AppException implements Exception {
  const AppException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => 'AppException(statusCode: $statusCode, message: $message)';
}

class UnauthorizedException extends AppException {
  const UnauthorizedException([super.message = 'Sessao expirada']) : super(statusCode: 401);
}

class ForbiddenException extends AppException {
  const ForbiddenException([super.message = 'Acesso negado']) : super(statusCode: 403);
}

class NotFoundException extends AppException {
  const NotFoundException([super.message = 'Recurso nao encontrado']) : super(statusCode: 404);
}

class ConflictException extends AppException {
  const ConflictException([super.message = 'Conflito detectado']) : super(statusCode: 409);
}

