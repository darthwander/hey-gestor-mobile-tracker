import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hey_gestor_mobile_tracker/src/core/constants/app_constants.dart';
import 'package:hey_gestor_mobile_tracker/src/core/error/app_exception.dart';
import 'package:hey_gestor_mobile_tracker/src/core/storage/secure_token_storage.dart';

final apiClientProvider = Provider<ApiClient>((ref) {
  final storage = ref.watch(secureTokenStorageProvider);
  return ApiClient(storage);
});

class ApiClient {
  ApiClient(this._storage)
      : dio = Dio(
          BaseOptions(
            baseUrl: AppConstants.defaultBaseUrl,
            connectTimeout: AppConstants.connectTimeout,
            receiveTimeout: AppConstants.receiveTimeout,
            headers: {'Accept': 'application/json'},
          ),
        ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _storage.readToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) {
          handler.reject(_mapError(error));
        },
      ),
    );
  }

  final Dio dio;
  final SecureTokenStorage _storage;

  DioException _mapError(DioException error) {
    final statusCode = error.response?.statusCode;
    final message = error.response?.data is Map<String, dynamic>
        ? (error.response?.data['message'] as String? ?? 'Falha na comunicacao com a API')
        : (error.message ?? 'Falha na comunicacao com a API');

    final exception = switch (statusCode) {
      401 => UnauthorizedException(message),
      403 => ForbiddenException(message),
      404 => NotFoundException(message),
      409 => ConflictException(message),
      _ => AppException(message, statusCode: statusCode),
    };

    return error.copyWith(error: exception);
  }
}

