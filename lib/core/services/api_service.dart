import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  /// Override at build time, e.g. --dart-define=API_BASE_URL=http://192.168.1.10:3000/api
  static const String configuredBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:3000/api',
  );

  static final List<String> _candidateBaseUrls = [
    configuredBaseUrl,
    'http://127.0.0.1:3000/api',
    'http://10.0.2.2:3000/api',
    'http://192.168.107.214:3000/api',
    'http://192.168.46.23:3000/api',
  ];

  String _activeBaseUrl = configuredBaseUrl;
  String? _token;

  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  String get baseUrl => _activeBaseUrl;

  void setToken(String token) {
    _token = token;
  }

  void clearToken() => _token = null;

  Map<String, String> get _headers {
    return {
      'Content-Type': 'application/json',
      if (_token != null) 'Authorization': 'Bearer $_token',
    };
  }

  Future<http.Response> _executeWithFallback(Future<http.Response> Function(String base) requestFn) async {
    try {
      final res = await requestFn(_activeBaseUrl).timeout(const Duration(milliseconds: 2500));
      return res;
    } catch (_) {
      for (final candidate in _candidateBaseUrls) {
        if (candidate == _activeBaseUrl) continue;
        try {
          final res = await requestFn(candidate).timeout(const Duration(milliseconds: 2000));
          _activeBaseUrl = candidate;
          return res;
        } catch (_) {
          continue;
        }
      }
      rethrow;
    }
  }

  Future<dynamic> get(String endpoint) async {
    final response = await _executeWithFallback(
      (base) => http.get(Uri.parse('$base$endpoint'), headers: _headers),
    );
    return _handleResponse(response);
  }

  Future<dynamic> post(String endpoint, Map<String, dynamic> data) async {
    final response = await _executeWithFallback(
      (base) => http.post(
        Uri.parse('$base$endpoint'),
        headers: _headers,
        body: jsonEncode(data),
      ),
    );
    return _handleResponse(response);
  }

  dynamic _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      final decoded = jsonDecode(response.body);
      if (decoded['success'] == true) {
        return decoded['data'] ?? decoded;
      }
      throw Exception(decoded['message'] ?? 'API Error');
    } else {
      throw Exception('HTTP Error: ${response.statusCode}');
    }
  }

  // --- Specific Endpoints for Consumer ---
  
  Future<List<dynamic>> getProduce({String? category}) async {
    String endpoint = '/consumers/produce';
    if (category != null) {
      endpoint += '?category=$category';
    }
    return await get(endpoint) as List<dynamic>;
  }

  Future<List<dynamic>> getMandiRates() async {
    return await get('/consumers/mandi-rates') as List<dynamic>;
  }

  Future<List<dynamic>> getCategories() async {
    return await get('/consumers/categories') as List<dynamic>;
  }

  Future<dynamic> placeOrder(Map<String, dynamic> orderData) async {
    return await post('/consumers/orders', orderData);
  }

  Future<Map<String, dynamic>> createConsumerSession({
    required String mobile,
    required String otp,
    String? fullName,
    String? pincode,
  }) async {
    final result = await post('/auth/consumer/session', {
      'mobile': mobile,
      'otp': otp,
      if (fullName != null) 'full_name': fullName,
      if (pincode != null) 'pincode': pincode,
    }) as Map<String, dynamic>;
    setToken(result['token'] as String);
    return result;
  }
}
