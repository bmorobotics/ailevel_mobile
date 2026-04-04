import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants.dart';
import '../models/article.dart';
import '../models/user.dart';
import 'auth_service.dart';
import 'api_config_service.dart';

class ApiService {
  ApiService(this._dio);
  final Dio _dio;

  // ── Auth ────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> login(String email, String password) async {
    final r = await _dio.post('/auth/login', data: {'email': email, 'password': password});
    return r.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String fullName,
    required String cefrLevel,
    required List<String> interests,
    int readingGoalDaily = 2,
  }) async {
    final r = await _dio.post('/auth/register', data: {
      'email': email,
      'password': password,
      'full_name': fullName,
      'cefr_level': cefrLevel,
      'interests': interests,
      'reading_goal_daily': readingGoalDaily,
    });
    return r.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> googleLogin(String idToken) async {
    final r = await _dio.post('/auth/google', data: {'id_token': idToken});
    return r.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> changePassword({
    String? oldPassword,
    required String newPassword,
  }) async {
    final r = await _dio.post('/auth/change-password', data: {
      if (oldPassword != null) 'old_password': oldPassword,
      'new_password': newPassword,
    });
    return r.data as Map<String, dynamic>;
  }

  Future<void> logoutAll() => _dio.post('/auth/logout-all');

  Future<void> forgotPassword(String email) async {
    await _dio.post('/auth/forgot-password', data: {'email': email});
  }

  // ── User / Profile ──────────────────────────────────────────────────────

  Future<UserProfile> getProfile() async {
    final r = await _dio.get('/users/me/profile');
    return UserProfile.fromJson(r.data as Map<String, dynamic>);
  }

  Future<void> updateReadingGoal(int goal) async {
    await _dio.put('/users/me/reading-goal', data: {'reading_goal_daily': goal});
  }

  Future<void> updateNotification(int? hour) async {
    await _dio.put('/users/me/notification', data: {'notification_hour': hour});
  }

  Future<void> updateInterests(List<String> topics) async {
    await _dio.put('/users/me/interests', data: {'topics': topics});
  }

  Future<void> updateLevel(String level) async {
    await _dio.put('/users/me/level', data: {'cefr_level': level});
  }

  Future<void> deleteAccount() => _dio.delete('/users/me');

  // ── Feed ────────────────────────────────────────────────────────────────

  Future<List<ArticleSummary>> getFeed({
    String? level,
    String? topic,
    String? cursor,
  }) async {
    final params = <String, dynamic>{'limit': feedPageSize};
    if (level != null) params['level'] = level;
    if (topic != null) params['topic'] = topic;
    if (cursor != null) params['cursor'] = cursor;

    final r = await _dio.get('/feed', queryParameters: params);
    final items = r.data['items'] as List;
    return items.map((e) => ArticleSummary.fromJson(e as Map<String, dynamic>)).toList();
  }

  // ── Article ─────────────────────────────────────────────────────────────

  Future<ArticleDetail> getArticle(String id, String level) async {
    final r = await _dio.get('/articles/$id', queryParameters: {'level': level});
    return ArticleDetail.fromJson(r.data as Map<String, dynamic>);
  }

  Future<List<Map<String, dynamic>>> getQuiz(String articleId) async {
    final r = await _dio.get('/articles/$articleId/quiz');
    return List<Map<String, dynamic>>.from(r.data as List);
  }

  Future<void> submitQuiz(String articleId, List<int> answers) async {
    await _dio.post('/articles/$articleId/quiz/submit', data: {'answers': answers});
  }

  Future<void> markRead(
    String articleId, {
    required String level,
    required int readPct,
    required int durationSec,
  }) async {
    await _dio.post('/articles/$articleId/read', data: {
      'level': level,
      'read_pct': readPct,
      'duration_sec': durationSec,
    });
  }

  Future<void> toggleFavorite(String articleId, {required bool favorite}) async {
    if (favorite) {
      await _dio.post('/articles/$articleId/favorite');
    } else {
      await _dio.delete('/articles/$articleId/favorite');
    }
  }
}

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(BaseOptions(baseUrl: apiBaseUrl));
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final configService = ref.read(apiConfigServiceProvider);
        final savedUrl = await configService.getBaseUrl();
        if (savedUrl != null && savedUrl.isNotEmpty) {
          options.baseUrl = savedUrl;
        }
        final auth = ref.read(authServiceProvider);
        final token = await auth.getAccessToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
    ),
  );
  return dio;
});

final apiServiceProvider = Provider<ApiService>((ref) {
  return ApiService(ref.read(dioProvider));
});
