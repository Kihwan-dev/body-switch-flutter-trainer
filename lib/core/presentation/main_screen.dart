import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/members/presentation/pages/members_page.dart';
import '../../features/messages/presentation/pages/messages_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../theme/app_colors.dart';

// 현재 선택된 탭 인덱스 Provider
final selectedTabIndexProvider = StateProvider<int>((ref) => 0);

class MainScreen extends ConsumerWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(selectedTabIndexProvider);

    final pages = [
      const HomePage(),
      const MembersPage(),
      const MessagesPage(),
      const ProfilePage(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: Theme(
        data: Theme.of(context).copyWith(
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
        ),
        child: BottomNavigationBar(
          currentIndex: selectedIndex,
          onTap: (index) {
            ref.read(selectedTabIndexProvider.notifier).state = index;
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: AppColors.white,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.color94,
          showSelectedLabels: false,
          showUnselectedLabels: false,
          elevation: 8,
          items: [
            BottomNavigationBarItem(
              icon: Image.asset('assets/images/calendar.png', width: 24, height: 24, color: AppColors.color94),
              activeIcon: Image.asset('assets/images/calendar_green.png', width: 24, height: 24),
              label: '',
            ),
            BottomNavigationBarItem(
              icon: Image.asset('assets/images/people.png', width: 24, height: 24, color: AppColors.color94),
              activeIcon: Image.asset('assets/images/people_green.png', width: 24, height: 24),
              label: '',
            ),
            BottomNavigationBarItem(
              icon: Image.asset('assets/images/feed.png', width: 24, height: 24, color: AppColors.color94),
              activeIcon: Image.asset('assets/images/feed_green.png', width: 24, height: 24),
              label: '',
            ),
            BottomNavigationBarItem(
              icon: Image.asset('assets/images/person.png', width: 24, height: 24, color: AppColors.color94),
              activeIcon: Image.asset('assets/images/person_green.png', width: 24, height: 24),
              label: '',
            ),
          ],
        ),
      ),
    );
  }
}


