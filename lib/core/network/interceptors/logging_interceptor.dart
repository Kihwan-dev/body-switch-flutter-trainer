import "package:dio/dio.dart";
import "package:flutter/foundation.dart";

Interceptor createLoggingInterceptor() {
  return LogInterceptor(
    request: kDebugMode,
    requestHeader: kDebugMode,
    requestBody: kDebugMode,
    responseHeader: kDebugMode,
    responseBody: kDebugMode,
    error: kDebugMode,
  );
}
