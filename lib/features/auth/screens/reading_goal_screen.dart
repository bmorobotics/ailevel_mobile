import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme.dart';
import '../../../shared/services/api_service.dart';
import '../../../shared/services/auth_service.dart';

class ReadingGoalScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> registrationData;

  const ReadingGoalScreen({super.key, required this.registrationData});

  @override
  ConsumerState<ReadingGoalScreen> createState() => _ReadingGoalScreenState();
}

class _ReadingGoalScreenState extends ConsumerState<ReadingGoalScreen> {
  int _selected = 2;
  bool _loading = false;
  String? _error;

  static const _goals = [
    (value: 1, label: 'Günde 1', sub: 'Rahat tempo'),
    (value: 2, label: 'Günde 2', sub: 'Önerilen'),
    (value: 5, label: 'Günde 5', sub: 'Hızlı ilerleme'),
    (value: 10, label: 'Günde 10', sub: 'Yoğun çalışma'),
  ];

  Future<void> _complete() async {
    setState(() { _loading = true; _error = null; });
    try {
      final data = widget.registrationData;
      final api = ref.read(apiServiceProvider);
      final auth = ref.read(authServiceProvider);

      // Google kullanıcısı → sadece goal ve level/interests güncelle
      if (data['flow'] == 'google') {
        await Future.wait([
          api.updateLevel(data['level'] as String),
          api.updateInterests(List<String>.from(data['interests'] as List)),
          api.updateReadingGoal(_selected),
        ]);
      } else {
        // E-posta kayıt — hesabı oluştur
        final result = await api.register(
          email: data['email'] as String,
          password: data['password'] as String,
          fullName: data['name'] as String,
          cefrLevel: data['level'] as String,
          interests: List<String>.from(data['interests'] as List),
          readingGoalDaily: _selected,
        );
        await auth.saveTokens(
          accessToken: result['access_token'] as String,
          refreshToken: result['refresh_token'] as String,
        );
      }

      if (mounted) context.go('/home');
    } catch (e) {
      setState(() => _error = 'Bir hata oluştu, tekrar deneyin.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Text(
                'Günlük hedefin ne?',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Her gün kaç makale okumak istersin?',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 32),
              ..._goals.map((g) => _GoalTile(
                    value: g.value,
                    label: g.label,
                    sub: g.sub,
                    selected: _selected == g.value,
                    onTap: () => setState(() => _selected = g.value),
                  )),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ],
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _complete,
                  child: _loading
                      ? const SizedBox(height: 20, width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text('Başlayalım!'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GoalTile extends StatelessWidget {
  final int value;
  final String label;
  final String sub;
  final bool selected;
  final VoidCallback onTap;

  const _GoalTile({
    required this.value,
    required this.label,
    required this.sub,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primary.withValues(alpha: 0.12) : AppTheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppTheme.primary : AppTheme.onSurfaceVariant.withValues(alpha: 0.2),
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.local_fire_department,
              color: selected ? AppTheme.primary : AppTheme.onSurfaceVariant,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: selected ? AppTheme.primary : AppTheme.onSurface,
                            fontWeight: FontWeight.w600,
                          )),
                  Text(sub,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: AppTheme.onSurfaceVariant)),
                ],
              ),
            ),
            if (selected)
              Icon(Icons.check_circle, color: AppTheme.primary),
          ],
        ),
      ),
    );
  }
}
