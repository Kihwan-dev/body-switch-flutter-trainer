import "package:flutter/foundation.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

import "../../features/auth/presentation/providers/auth_session_provider.dart";

class RouterNotifier extends ChangeNotifier {
  RouterNotifier(this._ref) {
    _ref.listen(
      authSessionProvider,
      (previous, next) {
        notifyListeners();
      },
    );
  }

  final Ref _ref;

  // 현재 로그인 여부를 반환
  bool get isLoggedIn => _ref.read(authSessionProvider) != null;
}
