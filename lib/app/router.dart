import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/screens/splash_screen.dart';
import '../features/auth/screens/onboarding_screen.dart';
import '../features/auth/screens/level_selection_screen.dart';
import '../features/auth/screens/interest_selection_screen.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/feed/screens/home_feed_screen.dart';
import '../features/article/screens/article_detail_screen.dart';
import '../features/quiz/screens/quiz_screen.dart';
import '../features/profile/screens/profile_screen.dart';
import '../shared/services/auth_service.dart';

// Bottom navigation shell scaffold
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
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

// Placeholder for LevelCompareScreen until implemented
class LevelCompareScreen extends StatelessWidget {
  const LevelCompareScreen({super.key, required this.articleId});
  final String articleId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Level Compare')),
      body: Center(child: Text('Compare levels for article $articleId')),
    );
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final authService = ref.watch(authServiceProvider);

  return GoRouter(
    initialLocation: '/',
    debugLogDiagnostics: false,
    redirect: (context, state) async {
      final isLoggedIn = await authService.isLoggedIn();
      final location = state.matchedLocation;

      // Public routes that don't require authentication
      const publicRoutes = ['/', '/onboarding', '/level-select', '/interests', '/login'];
      final isPublicRoute = publicRoutes.contains(location);

      if (!isLoggedIn && !isPublicRoute) {
        return '/login';
      }
      if (isLoggedIn && location == '/login') {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/level-select',
        builder: (context, state) => const LevelSelectionScreen(),
      ),
      GoRoute(
        path: '/interests',
        builder: (context, state) => const InterestSelectionScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            _AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeFeedScreen(),
                routes: [
                  GoRoute(
                    path: 'article/:id',
                    builder: (context, state) => ArticleDetailScreen(
                      articleId: state.pathParameters['id']!,
                    ),
                    routes: [
                      GoRoute(
                        path: 'quiz',
                        builder: (context, state) => QuizScreen(
                          articleId: state.pathParameters['id']!,
                        ),
                      ),
                      GoRoute(
                        path: 'compare',
                        builder: (context, state) => LevelCompareScreen(
                          articleId: state.pathParameters['id']!,
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'quiz/:articleId',
                    builder: (context, state) => QuizScreen(
                      articleId: state.pathParameters['articleId']!,
                    ),
                  ),
                  GoRoute(
                    path: 'compare/:id',
                    builder: (context, state) => LevelCompareScreen(
                      articleId: state.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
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
            Text('Page not found: ${state.error}'),
            TextButton(
              onPressed: () => context.go('/'),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );
});
