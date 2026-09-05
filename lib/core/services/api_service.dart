import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String _productionBaseUrl =
      'https://kishan-sathi-backend-production.up.railway.app/api';

  static const String configuredBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: _productionBaseUrl,
  );

  static final List<String> _candidateBaseUrls = [
    _productionBaseUrl,
    if (configuredBaseUrl != _productionBaseUrl) configuredBaseUrl,
    'http://10.0.2.2:3000/api',
    'http://localhost:3000/api',
    'http://192.168.107.214:3000/api',
    'http://192.168.46.23:3000/api',
    'http://127.0.0.1:3000/api',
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
    final isPrimaryHttps = _activeBaseUrl.startsWith('https://');
    final primaryTimeout = isPrimaryHttps ? const Duration(seconds: 25) : const Duration(seconds: 5);

    try {
      final res = await requestFn(_activeBaseUrl).timeout(primaryTimeout);
      return res;
    } catch (_) {
      // If primary was HTTPS (e.g. Railway) and timed out waking up, retry once
      if (isPrimaryHttps) {
        try {
          final retryRes = await requestFn(_activeBaseUrl).timeout(const Duration(seconds: 20));
          return retryRes;
        } catch (_) {}
      }

      for (final candidate in _candidateBaseUrls) {
        if (candidate == _activeBaseUrl) continue;
        final isHttps = candidate.startsWith('https://');
        final timeout = isHttps ? const Duration(seconds: 20) : const Duration(milliseconds: 2500);
        try {
          final res = await requestFn(candidate).timeout(timeout);
          _activeBaseUrl = candidate;
          return res;
        } catch (_) {
          continue;
        }
      }
      throw Exception('Could not connect to backend server. Please check your internet connection or try again as the server wakes up.');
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

  Future<dynamic> put(String endpoint, Map<String, dynamic> data) async {
    final response = await _executeWithFallback(
      (base) => http.put(
        Uri.parse('$base$endpoint'),
        headers: _headers,
        body: jsonEncode(data),
      ),
    );
    return _handleResponse(response);
  }

  dynamic _handleResponse(http.Response response) {
    dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      decoded = null;
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (decoded is Map && decoded['success'] == true) {
        return decoded['data'] ?? decoded;
      }
      return decoded;
    } else {
      final msg = (decoded is Map ? decoded['message'] : null) ?? 'HTTP Error ${response.statusCode}';
      throw Exception(msg);
    }
  }

  // --- Specific Endpoints for Consumer ---
  
  Future<Map<String, dynamic>> getAssignedDarkstore({String? pincode, String? district}) async {
    String endpoint = '/consumers/assigned-darkstore';
    final params = <String>[];
    if (pincode != null && pincode.isNotEmpty) params.add('pincode=$pincode');
    if (district != null && district.isNotEmpty) params.add('district=$district');
    if (params.isNotEmpty) endpoint += '?${params.join('&')}';
    final result = await get(endpoint);
    return result as Map<String, dynamic>;
  }

  Future<List<dynamic>> getDarkstores() async {
    final result = await get('/darkstores');
    return result as List<dynamic>;
  }

  Future<List<dynamic>> getProduce({
    String? darkstoreId,
    String? category,
    String? search,
    String? pincode,
    String? district,
  }) async {
    String endpoint = '/consumers/produce';
    final params = <String>[];
    if (darkstoreId != null && darkstoreId.isNotEmpty) params.add('darkstore_id=$darkstoreId');
    if (category != null && category.isNotEmpty && category != 'All') params.add('category=$category');
    if (search != null && search.isNotEmpty) params.add('search=$search');
    if (pincode != null && pincode.isNotEmpty) params.add('pincode=$pincode');
    if (district != null && district.isNotEmpty) params.add('district=$district');
    if (params.isNotEmpty) endpoint += '?${params.join('&')}';
    
    final result = await get(endpoint);
    if (result is List) return result;
    if (result is Map && result['data'] is List) return result['data'] as List<dynamic>;
    return [];
  }

  Future<List<dynamic>> getMandiRates() async {
    return await get('/consumers/mandi-rates') as List<dynamic>;
  }

  Future<List<dynamic>> getCategories({String? darkstoreId}) async {
    String endpoint = '/consumers/categories';
    if (darkstoreId != null && darkstoreId.isNotEmpty) {
      endpoint += '?darkstore_id=$darkstoreId';
    }
    return await get(endpoint) as List<dynamic>;
  }

  Future<dynamic> placeOrder(Map<String, dynamic> orderData) async {
    return await post('/consumers/orders', orderData);
  }

  Future<Map<String, dynamic>> requestStockNotification({
    required String darkstoreId,
    required String productName,
    String? itemId,
    String? consumerPhone,
    String? consumerName,
  }) async {
    final payload = <String, dynamic>{
      'darkstore_id': darkstoreId,
      'product_name': productName,
    };
    if (itemId != null) payload['item_id'] = itemId;
    if (consumerPhone != null) payload['consumer_phone'] = consumerPhone;
    if (consumerName != null) payload['consumer_name'] = consumerName;

    final result = await post('/consumers/notify-stock', payload);
    return result as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> createConsumerSession({
    required String mobile,
    required String otp,
    String? fullName,
    String? pincode,
    String? district,
  }) async {
    final payload = <String, dynamic>{
      'mobile': mobile,
      'otp': otp,
    };
    if (fullName != null) payload['full_name'] = fullName;
    if (pincode != null) payload['pincode'] = pincode;
    if (district != null) payload['district'] = district;

    final result = await post('/auth/consumer/session', payload) as Map<String, dynamic>;
    if (result['token'] != null) {
      setToken(result['token'] as String);
    }
    return result;
  }

  Future<Map<String, dynamic>> loginWithCredentials({
    required String identifier,
    required String pinOrPassword,
  }) async {
    final result = await post('/auth/login', {
      'username': identifier,
      'mobile': identifier,
      'pin': pinOrPassword,
      'password': pinOrPassword,
    }) as Map<String, dynamic>;
    if (result['token'] != null) {
      setToken(result['token'] as String);
    }
    return result;
  }

  Future<Map<String, dynamic>> registerConsumer({
    required String name,
    required String phone,
    required String pincode,
    String? district,
    String? address,
    String? pinOrPassword,
  }) async {
    final payload = <String, dynamic>{
      'role': 'consumer',
      'full_name': name,
      'mobile': phone,
      'username': phone,
      'pincode': pincode,
      'pin': pinOrPassword ?? '1234',
    };
    if (district != null) payload['district'] = district;

    final result = await post('/auth/register', payload) as Map<String, dynamic>;
    if (result['token'] != null) {
      setToken(result['token'] as String);
    }
    return result;
  }

  Future<Map<String, dynamic>> getMe() async {
    final result = await get('/auth/me');
    return result as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> lookupMobile(String mobile) async {
    final clean = mobile.replaceAll(RegExp(r'\D'), '');
    final clean10 = clean.length > 10 ? clean.substring(clean.length - 10) : clean;
    final result = await get('/auth/lookup?mobile=$clean10');
    return result as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    final result = await put('/auth/profile', data);
    return result as Map<String, dynamic>;
  }
}

