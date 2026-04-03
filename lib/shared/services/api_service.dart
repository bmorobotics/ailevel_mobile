import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants.dart';
import '../models/article.dart';
import 'auth_service.dart';

class ApiService {
  ApiService(this._dio, this._auth);

  final Dio _dio;
  final AuthService _auth;

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await _dio.post('/auth/login', data: {
      'email': email,
      'password': password,
    });
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String cefrLevel,
    required List<String> interests,
  }) async {
    final response = await _dio.post('/auth/register', data: {
      'email': email,
      'password': password,
      'cefr_level': cefrLevel,
      'interests': interests,
    });
    return response.data as Map<String, dynamic>;
  }

  Future<List<ArticleSummary>> getFeed({
    String? level,
    String? topic,
    String? cursor,
  }) async {
    final params = <String, dynamic>{'limit': feedPageSize};
    if (level != null) params['level'] = level;
    if (topic != null) params['topic'] = topic;
    if (cursor != null) params['cursor'] = cursor;

    final response = await _dio.get('/feed', queryParameters: params);
    final items = response.data['items'] as List;
    return items.map((e) => ArticleSummary.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<ArticleDetail> getArticle(String id, String level) async {
    final response = await _dio.get('/articles/$id', queryParameters: {'level': level});
    return ArticleDetail.fromJson(response.data as Map<String, dynamic>);
  }

  Future<List<Map<String, dynamic>>> getQuiz(String articleId) async {
    final response = await _dio.get('/articles/$articleId/quiz');
    return List<Map<String, dynamic>>.from(response.data as List);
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
  return ApiService(ref.read(dioProvider), ref.read(authServiceProvider));
});
