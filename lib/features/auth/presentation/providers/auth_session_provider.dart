import "package:flutter_riverpod/flutter_riverpod.dart";

import "auth_session_notifier.dart";
import "auth_session_state.dart";

final authSessionProvider = NotifierProvider<AuthSessionNotifier, AuthSessionState>(
  AuthSessionNotifier.new,
);
