import "package:body_switch_flutter_trainer/core/presentation/main_screen.dart";
import "package:body_switch_flutter_trainer/features/auth/domain/entities/auth_session_entity.dart";
import "package:body_switch_flutter_trainer/features/auth/presentation/providers/auth_session_provider.dart";
import "package:body_switch_flutter_trainer/features/auth/presentation/providers/auth_session_state.dart";
import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_svg/svg.dart";
import "package:go_router/go_router.dart";

import "../di/providers.dart";
import "../theme/app_colors.dart";

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  bool _started = false;

  late final ProviderSubscription<AuthSessionState> _sub;

  @override
  void initState() {
    super.initState();

    _sub = ref.listenManual<AuthSessionState>(authSessionProvider, (prev, next) {
      if (next is AuthAuthenticated) {
        ref.read(postLoginHomeRefreshProvider.notifier).state = true;
        ref.read(selectedTabIndexProvider.notifier).state = 0;
        context.go("/main");
      }
      if (next is AuthUnauthenticated) context.go("/login");
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(authSessionProvider.notifier).restoreSession();
    });
  }

  @override
  void dispose() {
    _sub.close();
    super.dispose();
  }

  Future<void> _startRestore() async {
    if (_started) return;
    _started = true;

    await ref.read(authSessionProvider.notifier).restoreSession();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Center(
        child: SvgPicture.asset(
          "assets/icons/ic_main_text_logo.svg",
          width: 300,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
