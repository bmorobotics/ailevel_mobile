import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/screens/splash_screen.dart';
import '../features/auth/screens/onboarding_screen.dart';
import '../features/auth/screens/level_selection_screen.dart';
import '../features/auth/screens/interest_selection_screen.dart';
import '../features/auth/screens/reading_goal_screen.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/email_login_screen.dart';
import '../features/auth/screens/register_screen.dart';
import '../features/feed/screens/home_feed_screen.dart';
import '../features/article/screens/article_detail_screen.dart';
import '../features/quiz/screens/quiz_screen.dart';
import '../features/profile/screens/profile_screen.dart';
import '../features/settings/screens/api_config_screen.dart';
import '../features/settings/screens/settings_screen.dart';
import '../shared/services/auth_service.dart';
import '../shared/services/api_config_service.dart';

class _AppShell extends StatelessWidget {
  const _AppShell({required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: navigationShell.currentIndex,
        onTap: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.newspaper_outlined),
            activeIcon: Icon(Icons.newspaper),
            label: 'Feed',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

class LevelCompareScreen extends StatelessWidget {
  const LevelCompareScreen({super.key, required this.articleId});
  final String articleId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Seviyeleri Karşılaştır')),
      body: Center(child: Text('Article: $articleId')),
    );
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final authService = ref.watch(authServiceProvider);

  return GoRouter(
    initialLocation: '/',
    debugLogDiagnostics: false,
    redirect: (context, state) async {
      final location = state.matchedLocation;

      // API config kontrolü
      if (location != '/api-config') {
        final isConfigured = await ref.read(apiConfigServiceProvider).isConfigured;
        if (!isConfigured) return '/api-config';
      }

      final isLoggedIn = await authService.isLoggedIn;

      const publicRoutes = [
        '/', '/onboarding', '/login', '/email-login', '/register',
        '/level-select', '/interest-selection', '/reading-goal',
        '/forgot-password', '/api-config',
      ];
      final isPublicRoute = publicRoutes.contains(location);

      if (!isLoggedIn && !isPublicRoute) return '/login';
      if (isLoggedIn && (location == '/login' || location == '/email-login')) return '/home';
      return null;
    },
    routes: [
      // ── Config ───────────────────────────────────────────────────────────
      GoRoute(path: '/api-config', builder: (_, __) => const ApiConfigScreen()),

      // ── Auth ─────────────────────────────────────────────────────────────
      GoRoute(path: '/', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/email-login', builder: (_, __) => const EmailLoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
      GoRoute(path: '/forgot-password', builder: (_, __) => const ForgotPasswordScreen()),

      GoRoute(
        path: '/level-select',
        builder: (_, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return LevelSelectionScreen(registrationData: extra);
        },
      ),
      GoRoute(
        path: '/interest-selection',
        builder: (_, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return InterestSelectionScreen(registrationData: extra);
        },
      ),
      GoRoute(
        path: '/reading-goal',
        builder: (_, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return ReadingGoalScreen(registrationData: extra);
        },
      ),

      // ── Settings (unauthenticated-accessible subpages) ───────────────────
      GoRoute(path: '/settings/change-password', builder: (_, __) => const ChangePasswordScreen()),
      GoRoute(path: '/settings/notification', builder: (_, __) => const NotificationSettingsScreen()),
      GoRoute(path: '/settings/reading-goal', builder: (_, __) => const ReadingGoalSettingsScreen()),
      GoRoute(path: '/settings/interests', builder: (_, __) => const InterestSettingsScreen()),

      // ── Main app shell ───────────────────────────────────────────────────
      StatefulShellRoute.indexedStack(
        builder: (_, __, shell) => _AppShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/home',
              builder: (_, __) => const HomeFeedScreen(),
              routes: [
                GoRoute(
                  path: 'article/:id',
                  builder: (_, state) => ArticleDetailScreen(
                    articleId: state.pathParameters['id']!,
                    initialLevel: 'B1',
                  ),
                  routes: [
                    GoRoute(
                      path: 'quiz',
                      builder: (_, state) =>
                          QuizScreen(articleId: state.pathParameters['id']!),
                    ),
                    GoRoute(
                      path: 'compare',
                      builder: (_, state) =>
                          LevelCompareScreen(articleId: state.pathParameters['id']!),
                    ),
                  ],
                ),
                GoRoute(path: 'settings', builder: (_, __) => const SettingsScreen()),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/home/profile', builder: (_, __) => const ProfileScreen()),
          ]),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('Sayfa bulunamadı: ${state.error}'),
            TextButton(
              onPressed: () => context.go('/'),
              child: const Text('Ana Sayfaya Dön'),
            ),
          ],
        ),
      ),
    ),
  );
});
