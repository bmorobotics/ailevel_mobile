import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme.dart';
import '../../../shared/services/auth_service.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;

    final auth = ref.read(authServiceProvider);
    final isLoggedIn = await auth.isLoggedIn;

    if (!isLoggedIn) {
      if (mounted) context.go('/onboarding');
      return;
    }

    // Biyometrik etkinse doğrulama iste
    final biometricEnabled = await auth.isBiometricEnabled;
    if (biometricEnabled) {
      final ok = await auth.authenticateWithBiometric();
      if (!ok) {
        // Biyometrik başarısız → login'e yönlendir
        if (mounted) context.go('/login');
        return;
      }
    }

    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.newspaper, size: 72, color: AppTheme.primary),
            const SizedBox(height: 16),
            Text(
              'AI Level News',
              style: Theme.of(context)
                  .textTheme
                  .headlineLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 32),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
