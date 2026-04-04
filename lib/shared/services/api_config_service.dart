import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const _apiUrlKey = 'api_base_url';

class ApiConfigService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<String?> getBaseUrl() => _storage.read(key: _apiUrlKey);

  Future<void> saveBaseUrl(String ip, String port) async {
    final url = 'http://$ip:$port/api/v1';
    await _storage.write(key: _apiUrlKey, value: url);
  }

  Future<void> clear() => _storage.delete(key: _apiUrlKey);

  Future<bool> get isConfigured async {
    final url = await getBaseUrl();
    return url != null && url.isNotEmpty;
  }
}

final apiConfigServiceProvider =
    Provider<ApiConfigService>((ref) => ApiConfigService());
