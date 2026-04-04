import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:local_auth/local_auth.dart';

const _accessKey = 'access_token';
const _refreshKey = 'refresh_token';
const _biometricKey = 'biometric_enabled';

class AuthService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final LocalAuthentication _localAuth = LocalAuthentication();
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    // google-services.json kurulana kadar serverClientId gerekli
    // Google Cloud Console'dan Web Client ID alın
    scopes: ['email', 'profile'],
  );

  // ── Token yönetimi ──────────────────────────────────────────────────────

  Future<String?> getAccessToken() => _storage.read(key: _accessKey);
  Future<String?> getRefreshToken() => _storage.read(key: _refreshKey);

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await Future.wait([
      _storage.write(key: _accessKey, value: accessToken),
      _storage.write(key: _refreshKey, value: refreshToken),
    ]);
  }

  Future<void> clearTokens() async {
    await Future.wait([
      _storage.delete(key: _accessKey),
      _storage.delete(key: _refreshKey),
    ]);
    await _googleSignIn.signOut();
  }

  Future<bool> get isLoggedIn async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  // ── Biyometrik ──────────────────────────────────────────────────────────

  Future<bool> get isBiometricAvailable async {
    final isAvailable = await _localAuth.isDeviceSupported();
    if (!isAvailable) return false;
    final canCheck = await _localAuth.canCheckBiometrics;
    return canCheck;
  }

  Future<bool> get isBiometricEnabled async {
    final val = await _storage.read(key: _biometricKey);
    return val == 'true';
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    await _storage.write(key: _biometricKey, value: enabled ? 'true' : 'false');
  }

  Future<bool> authenticateWithBiometric() async {
    try {
      return await _localAuth.authenticate(
        localizedReason: 'AI Level News uygulamasına erişmek için doğrulayın',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false,
        ),
      );
    } catch (_) {
      return false;
    }
  }

  // ── Google Sign-In ──────────────────────────────────────────────────────

  /// Google ile giriş yapar ve ID token döner.
  /// google-services.json yapılandırılmamışsa null döner.
  Future<String?> getGoogleIdToken() async {
    try {
      final account = await _googleSignIn.signIn();
      if (account == null) return null;
      final auth = await account.authentication;
      return auth.idToken;
    } catch (_) {
      return null;
    }
  }

  Future<void> signOutGoogle() => _googleSignIn.signOut();
}

final authServiceProvider = Provider<AuthService>((ref) => AuthService());
