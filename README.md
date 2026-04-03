# ailevel-mobile

AI Level News platformunun Flutter mobil uygulaması (iOS + Android).

Kullanıcılar güncel haberleri kendi CEFR seviyelerinde okur, aynı haberi farklı seviyelerde karşılaştırır, kelime öğrenir ve quiz çözer.

---

## İçindekiler

- [Ekranlar ve Özellikler](#ekranlar-ve-özellikler)
- [Teknoloji Yığını](#teknoloji-yığını)
- [Proje Yapısı](#proje-yapısı)
- [Kurulum](#kurulum)
- [Backend Bağlantısı](#backend-bağlantısı)
- [Build & Deploy](#build--deploy)
- [Tema ve Tasarım](#tema-ve-tasarım)

---

## Ekranlar ve Özellikler

| Ekran | Açıklama |
|-------|---------|
| **Splash** | Uygulama açılışı, token kontrolü → feed/onboarding yönlendirme |
| **Onboarding** | 3 sayfalık PageView tanıtım |
| **Seviye Seçimi** | A1–C1 arası CEFR seviyesi seç |
| **İlgi Alanları** | En az 2 konu seç (technology, science, vb.) |
| **Giriş / Kayıt** | E-posta + şifre, JWT token |
| **Ana Feed** | Konu filtresi, infinite scroll, favori butonu |
| **Makale Detay** | Level switcher, kelime overlay, TTS (Phase 5) |
| **Quiz** | 5 soru, doğru/yanlış animasyonu, skor özeti |
| **Profil** | Streak, istatistikler, geçmiş, kaydedilen kelimeler |

### Level Switcher

Makale detay ekranında A1–C1 arasında geçiş yapılabilir. Henüz üretilmemiş seviyeler soluk gösterilir ve yüklenirken spinner döner. Seviye değişince içerik fade animasyonuyla güncellenir.

### Vocabulary Overlay

Makaleyi okurken herhangi bir kelimeye uzun basıldığında:
- Kelime + CEFR rozeti
- İngilizce tanım
- Örnek cümle
- Türkçe karşılık
- "Save Word" butonu

---

## Teknoloji Yığını

| Katman | Araç |
|--------|------|
| Framework | Flutter 3.19+ / Dart 3 |
| State Management | Riverpod 2 (`flutter_riverpod`) |
| Navigasyon | GoRouter |
| HTTP | Dio |
| Yerel Depolama | Isar (Hive değil — aktif geliştirme) |
| Güvenli Depolama | flutter_secure_storage (JWT token) |
| TTS | flutter_tts (Phase 5) |
| Push Bildirim | Firebase Cloud Messaging (Phase 5) |
| Font | Inter (Google Fonts) |

---

## Proje Yapısı

```
mobile/lib/
├── main.dart
├── app/
│   ├── router.dart          # GoRouter — tüm rotalar
│   └── theme.dart           # Renkler, CEFR level renkleri, Material 3
├── features/
│   ├── auth/screens/
│   │   ├── splash_screen.dart
│   │   ├── onboarding_screen.dart
│   │   ├── level_selection_screen.dart
│   │   ├── interest_selection_screen.dart
│   │   └── login_screen.dart
│   ├── feed/
│   │   ├── screens/home_feed_screen.dart
│   │   └── widgets/
│   │       ├── article_card.dart
│   │       └── level_badge.dart
│   ├── article/
│   │   ├── screens/article_detail_screen.dart
│   │   └── widgets/
│   │       ├── level_switcher.dart
│   │       └── vocabulary_overlay.dart
│   ├── quiz/screens/quiz_screen.dart
│   └── profile/screens/profile_screen.dart
└── shared/
    ├── constants.dart       # CEFR seviyeleri, konu listesi, API URL
    ├── models/
    │   ├── article.dart     # ArticleSummary, ArticleDetail, ArticleContent
    │   └── user.dart        # UserProfile
    └── services/
        ├── api_service.dart  # Dio + JWT interceptor, tüm API çağrıları
        └── auth_service.dart # Token yönetimi (flutter_secure_storage)
```

---

## Kurulum

### Gereksinimler

- Flutter 3.19+ (`flutter --version`)
- Dart 3+
- Android Studio veya Xcode (platform araçları)
- Backend çalışıyor olmalı (bkz. [Backend Bağlantısı](#backend-bağlantısı))

### Flutter Kurulumu

```bash
cd mobile

# Bağımlılıkları yükle
flutter pub get

# Uygulamayı çalıştır (bağlı cihaz/emülatör gerekli)
flutter run

# Belirli cihazda çalıştır
flutter run -d <device_id>

# Mevcut cihazları listele
flutter devices
```

### Analiz & Test

```bash
flutter analyze --fatal-infos
flutter test
```

---

## Backend Bağlantısı

API adresi `lib/shared/constants.dart` dosyasında tanımlıdır:

```dart
const String apiBaseUrl = 'https://api.ailevel.news/api/v1';
```

**Yerel geliştirme için** bu değeri değiştir:

```dart
// Android emülatör için
const String apiBaseUrl = 'http://10.0.2.2:8000/api/v1';

// iOS simülatör / fiziksel cihaz için
const String apiBaseUrl = 'http://192.168.1.X:8000/api/v1';
```

> Not: Android emülatöründe `localhost` çalışmaz, `10.0.2.2` (host IP) kullan.

---

## Build & Deploy

### Android

```bash
# Debug APK
flutter build apk --debug

# Release APK (imzasız)
flutter build apk --release

# App Bundle (Google Play için önerilen)
flutter build appbundle --release
```

**Keystore oluşturma (bir kez):**
```bash
keytool -genkey -v -keystore ailevel-key.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias ailevel
```

`android/key.properties` dosyası oluştur:
```properties
storePassword=<keystore şifresi>
keyPassword=<key şifresi>
keyAlias=ailevel
storeFile=../ailevel-key.jks
```

### iOS

```bash
# Release build (Xcode ile imzala)
flutter build ipa

# Simülatörde çalıştır
flutter run -d "iPhone 15"
```

Xcode'da:
1. `mobile/ios/Runner.xcworkspace` aç
2. Signing & Capabilities → Apple Developer hesabı seç
3. `Product → Archive` → App Store Connect'e yükle

### CI/CD (GitHub Actions)

Workflow: [`../infra/.github/workflows/ci.yml`](../infra/.github/workflows/ci.yml)

`push → main` sonrası Flutter analiz otomatik çalışır.

```yaml
- uses: subosito/flutter-action@v2
  with:
    flutter-version: "3.19.x"
- run: flutter pub get
- run: flutter analyze --fatal-infos
```

---

## Tema ve Tasarım

```dart
// lib/app/theme.dart
AppTheme.primary        = Color(0xFF6C63FF)  // Mor
AppTheme.secondary      = Color(0xFF00C9A7)  // Teal
AppTheme.background     = Color(0xFF0F0F1A)  // Koyu lacivert
AppTheme.surface        = Color(0xFF1A1A2E)
```

**CEFR Seviye Renkleri:**

| Seviye | Renk |
|--------|------|
| A1 | Yeşil `#4CAF50` |
| A2 | Açık yeşil `#8BC34A` |
| B1 | Mavi `#03A9F4` |
| B2 | Mor `#9C27B0` |
| C1 | Turuncu `#FF5722` |

---

## Hata Yönetimi

```dart
// 401 → token yenileme → retry
// Network hatası → kullanıcıya "Tekrar dene" butonu
// 202 → "İçerik hazırlanıyor, lütfen bekleyin" mesajı
```

DioException'lar `api_service.dart`'taki interceptor'da yakalanır. 401 hatalarında refresh token ile yenileme denenir, başarısız olursa login sayfasına yönlendirilir.

---

## Geliştirme Notları

- `Provider` kullanma → `Riverpod 2` kullan
- `Hive` kullanma → `Isar` kullan (aynı geliştirici, aktif bakım)
- `const` constructor'ları zorunlu tut (`flutter analyze` uyarır)
- Her feature için ayrı klasör yapısını koru (`features/<feature>/screens/` + `widgets/`)
- Rota tanımları sadece `app/router.dart`'ta — screen'lerde `context.go(...)` kullan
