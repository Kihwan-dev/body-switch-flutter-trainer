import "package:body_switch_flutter_trainer/core/push/fcm_service.dart";
import "package:body_switch_flutter_trainer/core/push/local_notification_service.dart";
import "package:firebase_core/firebase_core.dart";
import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:intl/date_symbol_data_local.dart";
import "package:flutter_dotenv/flutter_dotenv.dart";

import "core/theme/app_theme.dart";
import "core/router/app_router.dart";

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp();
    debugPrint("✅ Firebase initialized. apps=${Firebase.apps.length}");
  } catch (e, st) {
    debugPrint("❌ Firebase.initializeApp failed: $e");
    debugPrint("$st");
    rethrow;
  }
  await LocalNotificationService.instance.initialize();
  await FcmService.instance.initialize();

  await dotenv.load(fileName: ".env");
  await initializeDateFormatting("ko_KR", null);

  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: "Body Switch 트레이너",
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      routerConfig: router,
    );
  }
}
