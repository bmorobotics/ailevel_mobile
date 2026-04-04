import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme.dart';
import '../../../shared/constants.dart';
import '../../../shared/services/api_service.dart';
import '../../../shared/services/auth_service.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _biometricEnabled = false;
  bool _biometricAvailable = false;

  @override
  void initState() {
    super.initState();
    _loadBiometric();
  }

  Future<void> _loadBiometric() async {
    final auth = ref.read(authServiceProvider);
    final available = await auth.isBiometricAvailable;
    final enabled = await auth.isBiometricEnabled;
    if (mounted) setState(() { _biometricAvailable = available; _biometricEnabled = enabled; });
  }

  Future<void> _toggleBiometric(bool val) async {
    final auth = ref.read(authServiceProvider);
    if (val) {
      final ok = await auth.authenticateWithBiometric();
      if (!ok) return;
    }
    await auth.setBiometricEnabled(val);
    if (mounted) setState(() => _biometricEnabled = val);
  }

  Future<void> _logout() async {
    await ref.read(authServiceProvider).clearTokens();
    if (mounted) context.go('/login');
  }

  Future<void> _logoutAll() async {
    final confirmed = await _confirm(
      context,
      'Tüm Cihazlardan Çıkış',
      'Tüm cihazlardaki oturumların sonlandırılacak.',
    );
    if (!confirmed) return;
    try {
      await ref.read(apiServiceProvider).logoutAll();
    } catch (_) {}
    await ref.read(authServiceProvider).clearTokens();
    if (mounted) context.go('/login');
  }

  Future<void> _deleteAccount() async {
    final confirmed = await _confirm(
      context,
      'Hesabı Sil',
      'Hesabın kalıcı olarak silinecek. Bu işlem geri alınamaz.',
      destructive: true,
    );
    if (!confirmed) return;
    try {
      await ref.read(apiServiceProvider).deleteAccount();
    } catch (_) {}
    await ref.read(authServiceProvider).clearTokens();
    if (mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: ListView(
        children: [
          // ── Hesap ────────────────────────────────────────────────────────
          _SectionHeader('Hesap'),
          ListTile(
            leading: const Icon(Icons.school_outlined),
            title: const Text('Seviye değiştir'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/settings/change-level'),
          ),
          ListTile(
            leading: const Icon(Icons.interests_outlined),
            title: const Text('İlgi alanlarını düzenle'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/settings/interests'),
          ),
          ListTile(
            leading: const Icon(Icons.flag_outlined),
            title: const Text('Günlük okuma hedefi'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/settings/reading-goal'),
          ),
          ListTile(
            leading: const Icon(Icons.notifications_outlined),
            title: const Text('Bildirim saati'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/settings/notification'),
          ),

          // ── Güvenlik ─────────────────────────────────────────────────────
          _SectionHeader('Güvenlik'),
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: const Text('Şifre değiştir / ekle'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/settings/change-password'),
          ),
          if (_biometricAvailable)
            SwitchListTile(
              secondary: const Icon(Icons.fingerprint),
              title: const Text('Biyometrik giriş'),
              subtitle: const Text('Parmak izi / Yüz tanıma'),
              value: _biometricEnabled,
              onChanged: _toggleBiometric,
            ),
          ListTile(
            leading: const Icon(Icons.devices_outlined),
            title: const Text('Tüm cihazlardan çıkış yap'),
            onTap: _logoutAll,
          ),

          // ── Uygulama ────────────────────────────────────────────────────
          _SectionHeader('Uygulama'),
          ListTile(
            leading: const Icon(Icons.wifi_outlined),
            title: const Text('API bağlantı ayarları'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/api-config'),
          ),

          // ── Tehlike Bölgesi ──────────────────────────────────────────────
          _SectionHeader(''),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Çıkış yap'),
            onTap: _logout,
          ),
          ListTile(
            leading: Icon(Icons.delete_forever, color: Theme.of(context).colorScheme.error),
            title: Text('Hesabı sil',
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
            onTap: _deleteAccount,
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

// ── Şifre değiştir ekranı ─────────────────────────────────────────────────

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _oldCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _showOld = false, _showNew = false, _showConfirm = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _oldCtrl.dispose(); _newCtrl.dispose(); _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });
    try {
      final result = await ref.read(apiServiceProvider).changePassword(
        oldPassword: _oldCtrl.text.isNotEmpty ? _oldCtrl.text : null,
        newPassword: _newCtrl.text,
      );
      // Yeni tokenları kaydet
      await ref.read(authServiceProvider).saveTokens(
        accessToken: result['access_token'] as String,
        refreshToken: result['refresh_token'] as String,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Şifre güncellendi.')),
        );
        context.pop();
      }
    } catch (_) {
      setState(() => _error = 'Mevcut şifre hatalı veya bir sorun oluştu.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Şifre Değiştir')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _oldCtrl,
                decoration: InputDecoration(
                  labelText: 'Mevcut şifre (yoksa boş bırak)',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(_showOld ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setState(() => _showOld = !_showOld),
                  ),
                ),
                obscureText: !_showOld,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _newCtrl,
                decoration: InputDecoration(
                  labelText: 'Yeni şifre',
                  prefixIcon: const Icon(Icons.lock_reset),
                  suffixIcon: IconButton(
                    icon: Icon(_showNew ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setState(() => _showNew = !_showNew),
                  ),
                ),
                obscureText: !_showNew,
                validator: (v) {
                  if (v == null || v.length < 6) return 'En az 6 karakter';
                  if (v.length > 128) return 'En fazla 128 karakter';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _confirmCtrl,
                decoration: InputDecoration(
                  labelText: 'Yeni şifre tekrar',
                  prefixIcon: const Icon(Icons.lock_reset),
                  suffixIcon: IconButton(
                    icon: Icon(_showConfirm ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setState(() => _showConfirm = !_showConfirm),
                  ),
                ),
                obscureText: !_showConfirm,
                validator: (v) => v != _newCtrl.text ? 'Şifreler eşleşmiyor' : null,
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ],
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading
                      ? const SizedBox(height: 20, width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text('Kaydet'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Bildirim saati ekranı ─────────────────────────────────────────────────

class NotificationSettingsScreen extends ConsumerStatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  ConsumerState<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends ConsumerState<NotificationSettingsScreen> {
  bool _enabled = false;
  int _hour = 8;
  bool _loading = false;

  Future<void> _save() async {
    setState(() => _loading = true);
    try {
      await ref.read(apiServiceProvider).updateNotification(_enabled ? _hour : null);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bildirim ayarı kaydedildi.')),
        );
        context.pop();
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bildirim Saati')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Günlük hatırlatıcı'),
              subtitle: const Text('Her gün belirlediğin saatte bildirim al'),
              value: _enabled,
              onChanged: (v) => setState(() => _enabled = v),
            ),
            if (_enabled) ...[
              const SizedBox(height: 24),
              Text('Saat seç', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(24, (h) => ChoiceChip(
                  label: Text('${h.toString().padLeft(2, '0')}:00'),
                  selected: _hour == h,
                  onSelected: (_) => setState(() => _hour = h),
                )),
              ),
            ],
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _save,
                child: const Text('Kaydet'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Günlük hedef ekranı ───────────────────────────────────────────────────

class ReadingGoalSettingsScreen extends ConsumerStatefulWidget {
  const ReadingGoalSettingsScreen({super.key});

  @override
  ConsumerState<ReadingGoalSettingsScreen> createState() =>
      _ReadingGoalSettingsScreenState();
}

class _ReadingGoalSettingsScreenState
    extends ConsumerState<ReadingGoalSettingsScreen> {
  int _selected = 2;
  bool _loading = false;

  Future<void> _save() async {
    setState(() => _loading = true);
    try {
      await ref.read(apiServiceProvider).updateReadingGoal(_selected);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Hedef güncellendi.')),
        );
        context.pop();
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Günlük Okuma Hedefi')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            ...[1, 2, 5, 10].map((g) => ListTile(
              leading: Radio<int>(
                value: g,
                groupValue: _selected,
                onChanged: (v) => setState(() => _selected = v!),
              ),
              title: Text('Günde $g makale'),
              onTap: () => setState(() => _selected = g),
            )),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _save,
                child: const Text('Kaydet'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── İlgi alanları ayar ekranı ─────────────────────────────────────────────

class InterestSettingsScreen extends ConsumerStatefulWidget {
  const InterestSettingsScreen({super.key});

  @override
  ConsumerState<InterestSettingsScreen> createState() =>
      _InterestSettingsScreenState();
}

class _InterestSettingsScreenState extends ConsumerState<InterestSettingsScreen> {
  final Set<String> _selected = {};
  bool _loading = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final profile = await ref.read(apiServiceProvider).getProfile();
      _selected.addAll(profile.interests);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    if (_selected.isEmpty) return;
    setState(() => _saving = true);
    try {
      await ref.read(apiServiceProvider).updateInterests(_selected.toList());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('İlgi alanları güncellendi.')),
        );
        context.pop();
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('İlgi Alanları')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: topicList.map((topic) {
                      final isSelected = _selected.contains(topic);
                      return FilterChip(
                        label: Text(topicLabels[topic]!),
                        selected: isSelected,
                        onSelected: (val) {
                          setState(() {
                            if (val) _selected.add(topic);
                            else _selected.remove(topic);
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: (_saving || _selected.isEmpty) ? null : _save,
                      child: _saving
                          ? const SizedBox(height: 20, width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Text('Kaydet'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

// ── Şifremi unuttum ────────────────────────────────────────────────────────

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _emailCtrl = TextEditingController();
  bool _loading = false;
  bool _sent = false;

  @override
  void dispose() { _emailCtrl.dispose(); super.dispose(); }

  Future<void> _send() async {
    if (!_emailCtrl.text.contains('@')) return;
    setState(() => _loading = true);
    try {
      await ref.read(apiServiceProvider).forgotPassword(_emailCtrl.text.trim());
      if (mounted) setState(() => _sent = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Şifremi Unuttum')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _sent
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.mark_email_read, size: 72, color: AppTheme.secondary),
                  const SizedBox(height: 16),
                  const Text('Sıfırlama bağlantısı gönderildi.',
                      textAlign: TextAlign.center),
                  const SizedBox(height: 24),
                  TextButton(onPressed: () => context.go('/login'), child: const Text('Giriş ekranına dön')),
                ],
              )
            : Column(
                children: [
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _emailCtrl,
                    decoration: const InputDecoration(
                      labelText: 'E-posta adresin',
                      prefixIcon: Icon(Icons.mail_outline),
                    ),
                    keyboardType: TextInputType.emailAddress,
                    autofocus: true,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _send,
                      child: _loading
                          ? const SizedBox(height: 20, width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Text('Bağlantı Gönder'),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

// ── Yardımcılar ────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: AppTheme.onSurfaceVariant,
              letterSpacing: 0.8,
            ),
      ),
    );
  }
}

Future<bool> _confirm(
  BuildContext context,
  String title,
  String message, {
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('İptal')),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(
            'Devam Et',
            style: destructive ? const TextStyle(color: Colors.red) : null,
          ),
        ),
      ],
    ),
  );
  return result ?? false;
}
