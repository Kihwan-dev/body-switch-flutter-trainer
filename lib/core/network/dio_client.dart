import "package:body_switch_flutter_trainer/core/env/env.dart";
import "package:body_switch_flutter_trainer/core/network/interceptors/auth_interceptor.dart";
import "package:body_switch_flutter_trainer/core/network/interceptors/logging_interceptor.dart";
import "package:body_switch_flutter_trainer/core/storage/token_storage.dart";
import "package:dio/dio.dart";

class DioClient {
  DioClient(this._tokenStorage);

  final TokenStorage _tokenStorage;

  Dio create() {
    final dio = Dio(
      BaseOptions(
        baseUrl: Env.useUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        headers: {
          "Content-Type": "application/json",
        },
      ),
    );

    dio.interceptors.add(createLoggingInterceptor());
    dio.interceptors.add(AuthInterceptor(_tokenStorage));

    return dio;
  }
}
