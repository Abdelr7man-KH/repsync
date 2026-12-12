import 'package:convex_bottom_bar/convex_bottom_bar.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:repsync/resources/colors/appcolors.dart';
import 'package:repsync/screens/analytics_screen.dart';
import 'package:repsync/screens/auth_screen.dart';
import 'package:repsync/screens/dashboard_screen.dart';
import 'package:repsync/screens/onboard_screen.dart';
import 'package:repsync/screens/log_intake_screen.dart';
import 'package:repsync/screens/profile_screen.dart';
import 'package:repsync/screens/target_screen.dart';
import 'package:repsync/widget/repsync_appbar.dart';

final router = GoRouter(
  initialLocation: '/home',
  routes: [
        GoRoute(
      path: '/home',
      builder: (context, state) => const AuthScreen(),
    ),
    GoRoute(
      path: '/onboard',
      builder: (context, state) => const OnboardScreen(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return MainAppScaffold(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/target',
              builder: (context, state) {
                return TargetScreen(
                );
              },
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/log-intake',
              builder: (context, state) {
                return LogIntakeScreen(
                );
              },
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/dashboard',
              builder: (context, state) {
                return DashboardScreen(
                );
              },
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profile',
              builder: (context, state) {
                return ProfileScreen(
                );
              },
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/analytic',
              builder: (context, state) {
                return AnalyticsScreen(
                );
              },
            ),
          ],
        ),
      ],
    ),
  ],
);

class MainAppScaffold extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  const MainAppScaffold({super.key, required this.navigationShell});

  static const List<String> _branchTitles = [
    'Targets',
    'Log Intake',
    'Dashboard',
    'Profile',
    'Analytics',
  ];

  void _onTap(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final String currentTitle =
        _branchTitles[navigationShell.currentIndex.clamp(0, _branchTitles.length - 1)];

    return Scaffold(
      appBar: RepSyncAppBar(
        title: currentTitle,
        onProfileTap: () => _onTap(3), // Switches to the Profile tab
      ),
      body: navigationShell,
      bottomNavigationBar: ConvexAppBar(
        style: TabStyle.react,
        backgroundColor: AppColors.primary,
        activeColor: const Color(0xFFC3F400),
        color: const Color(0xFFC4C9AC),
        initialActiveIndex: navigationShell.currentIndex,
        onTap: _onTap,
        items: const [
          TabItem(icon: Icons.tune_outlined, title: 'Targets'),
          TabItem(icon: Icons.add_circle_outline, title: 'Log Intake'),
          TabItem(icon: Icons.dashboard_outlined, title: 'Dashboard'),
          TabItem(icon: Icons.person_outline, title: 'Profile'),
          TabItem(icon: Icons.analytics_outlined, title: 'Analytics'),
        ],
      ),
    );
  }
}