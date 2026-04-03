import "package:dio/dio.dart";
import "package:flutter/foundation.dart";
import "../../storage/token_storage.dart";

class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._tokenStorage);

  final TokenStorage _tokenStorage;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final path = options.path;

    // AOS처럼 인증 없이 호출해야 하는 엔드포인트는 토큰 부착 제외
    final skipAuth = path.contains("/trainer/api/v1/auth/login") || path.contains("/system/api/v1/version");

    if (skipAuth) {
      handler.next(options);
      return;
    }

    final token = await _tokenStorage.readAccessToken();

    if (token != null && token.isNotEmpty) {
      options.headers["Authorization"] = "Bearer $token";
    } else {
      debugPrint("[AuthInterceptor] Authorization NOT set ❌");
    }

    handler.next(options);
  }
}
