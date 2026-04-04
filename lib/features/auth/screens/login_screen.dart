import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme.dart';
import '../../../shared/services/auth_service.dart';
import '../../../shared/services/api_service.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  bool _googleLoading = false;
  String? _error;

  Future<void> _googleSignIn() async {
    setState(() { _googleLoading = true; _error = null; });
    try {
      final authService = ref.read(authServiceProvider);
      final idToken = await authService.getGoogleIdToken();
      if (idToken == null) {
        setState(() => _error = 'Google ile giriş iptal edildi.');
        return;
      }
      final result = await ref.read(apiServiceProvider).googleLogin(idToken);
      await authService.saveTokens(
        accessToken: result['access_token'] as String,
        refreshToken: result['refresh_token'] as String,
      );
      final isNew = result['is_new_user'] as bool? ?? false;
      if (!mounted) return;
      if (isNew) {
        context.go('/level-select');
      } else {
        context.go('/home');
      }
    } catch (e) {
      setState(() => _error = 'Google girişi başarısız. Google Cloud yapılandırması gerekebilir.');
    } finally {
      if (mounted) setState(() => _googleLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            children: [
              const Spacer(flex: 2),
              // Logo / başlık
              Icon(Icons.newspaper, size: 72, color: AppTheme.primary),
              const SizedBox(height: 16),
              Text(
                'AI Level News',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Seviyene göre haber oku, İngilizceni geliştir.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.onSurfaceVariant,
                    ),
                textAlign: TextAlign.center,
              ),
              const Spacer(flex: 2),

              // Google butonu
              _SocialButton(
                icon: _GoogleIcon(),
                label: 'Google ile devam et',
                onTap: _googleLoading ? null : _googleSignIn,
                loading: _googleLoading,
              ),
              const SizedBox(height: 12),

              // Ayraç
              Row(children: [
                const Expanded(child: Divider()),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text('veya', style: Theme.of(context).textTheme.bodySmall),
                ),
                const Expanded(child: Divider()),
              ]),
              const SizedBox(height: 12),

              // E-posta ile giriş
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.mail_outline),
                  label: const Text('E-posta ile giriş yap'),
                  onPressed: () => context.go('/email-login'),
                ),
              ),
              const SizedBox(height: 12),

              // Kayıt ol
              TextButton(
                onPressed: () => context.go('/onboarding'),
                child: const Text('Hesabın yok mu? Kayıt ol'),
              ),

              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 13),
                  textAlign: TextAlign.center,
                ),
              ],
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  final Widget icon;
  final String label;
  final VoidCallback? onTap;
  final bool loading;

  const _SocialButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: onTap,
        child: loading
            ? const SizedBox(
                height: 20, width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  icon,
                  const SizedBox(width: 12),
                  Text(label),
                ],
              ),
      ),
    );
  }
}

class _GoogleIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 20, height: 20,
      child: Icon(Icons.g_mobiledata, size: 24, color: Colors.red),
    );
  }
}
