import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:dio/dio.dart";

import "../network/dio_client.dart";
import "../storage/token_storage.dart";

// TokenStorage: 전역 1개만 쓰도록 Provider로 고정
final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return TokenStorage();
});

// Dio: TokenStorage 주입해서 인터셉터가 같은 스토리지를 보게 함
final dioProvider = Provider<Dio>((ref) {
  final tokenStorage = ref.read(tokenStorageProvider);
  return DioClient(tokenStorage).create();
});

final postLoginHomeRefreshProvider = StateProvider<bool>((ref) => false);
