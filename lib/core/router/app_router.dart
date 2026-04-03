import 'package:body_switch_flutter_trainer/features/auth/presentation/providers/auth_session_state.dart';
import 'package:body_switch_flutter_trainer/features/home/presentation/pages/lesson_memo_page.dart';
import 'package:body_switch_flutter_trainer/features/home/presentation/routes/reservation_member_detail_route_args.dart';
import 'package:body_switch_flutter_trainer/features/members/presentation/routes/member_detail_route_args.dart';
import 'package:body_switch_flutter_trainer/features/members/presentation/routes/search_member_route_args.dart';
import 'package:body_switch_flutter_trainer/features/messages/presentation/routes/chat_route_args.dart';
import 'package:body_switch_flutter_trainer/features/messages/presentation/routes/create_notes_route_args.dart';
import 'package:body_switch_flutter_trainer/features/messages/presentation/routes/lecture_notes_route_args.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/providers/auth_session_provider.dart';
import '../router/router_notifier.dart';

import '../../core/presentation/splash_screen.dart';
import '../../core/presentation/main_screen.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/home/presentation/pages/lesson_detail_page.dart';
import '../../features/home/presentation/pages/reservation_members_page.dart';
import '../../features/home/presentation/pages/reservation_complete_page.dart';
import '../../features/home/presentation/pages/reservation_member_detail_page.dart';
import '../../features/members/presentation/pages/member_detail_page.dart';
import '../../features/members/presentation/pages/search_member_page.dart';
import '../../features/messages/presentation/pages/chat_page.dart';
import '../../features/messages/presentation/pages/lecture_notes_page.dart';
import '../../features/messages/presentation/pages/create_note_page.dart';
import '../../features/profile/presentation/pages/profile_detail_page.dart';
import '../../features/profile/presentation/pages/introduction_page.dart';
import '../../features/profile/presentation/pages/review_management_page.dart';
import '../../features/profile/presentation/pages/settlement_page.dart';
import '../../features/profile/presentation/pages/announcement_page.dart';
import '../../features/notifications/presentation/pages/notification_page.dart';
import '../../features/face_auth/presentation/pages/face_auth_guide_page.dart';
import '../../features/face_auth/presentation/pages/face_camera_page.dart';

final routerNotifierProvider = Provider<RouterNotifier>((ref) {
  return RouterNotifier(ref);
});

final appRouterProvider = Provider<GoRouter>((ref) {
  final routerNotifier = ref.read(routerNotifierProvider);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: routerNotifier,
    redirect: (context, state) {
      final authState = ref.read(authSessionProvider);
      final isLoggedIn = authState is AuthAuthenticated;

      final location = state.matchedLocation;
      final isSplash = location == "/";
      final isLogin = location == "/login";

      if (!isLoggedIn) {
        if (isSplash || isLogin) return null;
        return "/login";
      }

      if (isSplash || isLogin) {
        return "/main";
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/main',
        name: 'main',
        builder: (context, state) => const MainScreen(),
      ),

      // Home Feature
      GoRoute(
        path: "/lesson-detail/:lessonId",
        name: "lesson-detail",
        builder: (context, state) {
          final lessonIdStr = state.pathParameters["lessonId"];
          final lessonId = int.tryParse(lessonIdStr ?? "");
          if (lessonId == null) {
            return const Scaffold(body: Center(child: Text("잘못된 접근입니다.")));
          }
          return LessonDetailPage(lessonId: lessonId);
        },
      ),
      GoRoute(
        path: "/lesson-memo/:lessonId",
        name: "lesson-memo",
        builder: (context, state) {
          final lessonIdStr = state.pathParameters["lessonId"];
          final lessonId = int.tryParse(lessonIdStr ?? "");
          if (lessonId == null) {
            return const Scaffold(body: Center(child: Text("잘못된 접근입니다.")));
          }

          final extra = state.extra as Map<String, dynamic>?;
          final memo = (extra?["memo"] as String?) ?? "";

          return LessonMemoPage(
            lessonId: lessonId,
            initialMemo: memo,
          );
        },
      ),

      GoRoute(
        path: '/select-member',
        name: 'select-member',
        builder: (context, state) => const ReservationMembersPage(),
      ),
      GoRoute(
        path: "/member-detail",
        name: "member-detail",
        builder: (context, state) {
          final args = state.extra as MemberDetailRouteArgs;
          return MemberDetailPage(args: args);
        },
      ),

      GoRoute(
        path: "/reservation/members",
        name: "reservation-members",
        builder: (context, state) => const ReservationMembersPage(),
      ),
      GoRoute(
        path: "/reservation/member-detail",
        name: "reservation-member-detail",
        builder: (context, state) {
          final args = state.extra as ReservationMemberDetailRouteArgs;

          return ReservationMemberDetailPage(
            memberId: args.memberId,
            memberName: args.memberName,
          );
        },
      ),
      GoRoute(
        path: "/reservation/complete",
        name: "reservation-complete",
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;

          return ReservationCompletePage(
            memberId: extra?["memberId"] as String?,
            memberName: extra?["memberName"] as String?,
            courseTicketId: extra?["courseTicketId"] as int?,
            ticketName: extra?["ticketName"] as String?,
            memberCourseTicketId: extra?["memberCourseTicketId"] as int?,
          );
        },
      ),

      // Members Feature
      GoRoute(
        path: '/search-member',
        name: 'search-member',
        builder: (context, state) {
          final args = state.extra as SearchMemberRouteArgs;

          return SearchMemberPage(
            branchId: args.branchId,
            classType: args.classType,
          );
        },
      ),

      // Messages Feature
      GoRoute(
        path: "/chat",
        name: "chat",
        builder: (context, state) {
          final args = state.extra as ChatRouteArgs;
          return ChatPage(
            memberUserId: args.memberUserId,
            memberName: args.memberName,
          );
        },
      ),
      GoRoute(
        path: "/lecture-notes",
        name: "lecture-notes",
        builder: (context, state) {
          final args = state.extra as LectureNotesRouteArgs?;
          return LectureNotesPage(
            memberId: args?.memberId,
            memberName: args?.memberName,
          );
        },
      ),

      GoRoute(
        path: "/create-note",
        name: "create-note",
        builder: (context, state) {
          final args = state.extra as CreateNoteRouteArgs?;

          return CreateNotePage(
            memberId: args?.memberId,
            memberName: args?.memberName,
            note: args?.note,
          );
        },
      ),

      // Profile Feature
      GoRoute(
        path: '/profile-detail',
        name: 'profile-detail',
        builder: (context, state) => const ProfileDetailPage(),
      ),
      GoRoute(
        path: '/introduction',
        name: 'introduction',
        builder: (context, state) => const IntroductionPage(),
      ),
      GoRoute(
        path: '/review-management',
        name: 'review-management',
        builder: (context, state) => const ReviewManagementPage(),
      ),
      GoRoute(
        path: '/settlement',
        name: 'settlement',
        builder: (context, state) => const SettlementPage(),
      ),
      GoRoute(
        path: '/announcement',
        name: 'announcement',
        builder: (context, state) => const AnnouncementPage(),
      ),

      // Notification
      GoRoute(
        path: '/notification',
        name: 'notification',
        builder: (context, state) => const NotificationPage(),
      ),

      // Face Authentication
      GoRoute(
        path: '/face-auth-guide',
        name: 'face-auth-guide',
        builder: (context, state) => const FaceAuthGuidePage(),
      ),
      GoRoute(
        path: '/face-camera',
        name: 'face-camera',
        builder: (context, state) => const FaceCameraPage(),
      ),
    ],
  );
});
