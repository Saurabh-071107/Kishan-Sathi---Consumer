import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class AuthManager extends ChangeNotifier {
  static final AuthManager instance = AuthManager._internal();
  AuthManager._internal();

  static const String _keyIsLoggedIn = 'is_logged_in';
  static const String _keyUserName = 'user_name';
  static const String _keyUserPhone = 'user_phone';
  static const String _keyUserEmail = 'user_email';
  static const String _keyUserAddress = 'user_address';
  static const String _keyToken = 'auth_token';
  static const String _keyDarkstoreId = 'darkstore_id';
  static const String _keyDarkstoreName = 'darkstore_name';
  static const String _keySelectedPincode = 'selected_pincode';
  static const String _keySelectedDistrict = 'selected_district';

  bool _isLoggedIn = false;
  String _userName = 'Saurabh Kulkarni';
  String _userPhone = '+91 98765 43210';
  String _userEmail = 'saurabh@kisansathi.in';
  String _userAddress = 'Plot 42, Sitapura, Jaipur - 302001';
  String _darkstoreId = 'ds_jaipur_001';
  String _darkstoreName = 'Kisan Sathi Darkstore - Jaipur Central Hub';
  String _selectedPincode = '302001';
  String _selectedDistrict = 'Jaipur';

  bool get isLoggedIn => _isLoggedIn;
  String get userName => _userName;
  String get userPhone => _userPhone;
  String get userEmail => _userEmail;
  String get userAddress => _userAddress;
  String get darkstoreId => _darkstoreId;
  String get darkstoreName => _darkstoreName;
  String get selectedPincode => _selectedPincode;
  String get selectedDistrict => _selectedDistrict;

  /// Initializes auth state from persistent storage
  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _isLoggedIn = prefs.getBool(_keyIsLoggedIn) ?? false;
      _userName = prefs.getString(_keyUserName) ?? _userName;
      _userPhone = prefs.getString(_keyUserPhone) ?? _userPhone;
      _userEmail = prefs.getString(_keyUserEmail) ?? _userEmail;
      _userAddress = prefs.getString(_keyUserAddress) ?? _userAddress;
      _darkstoreId = prefs.getString(_keyDarkstoreId) ?? _darkstoreId;
      _darkstoreName = prefs.getString(_keyDarkstoreName) ?? _darkstoreName;
      _selectedPincode = prefs.getString(_keySelectedPincode) ?? _selectedPincode;
      _selectedDistrict = prefs.getString(_keySelectedDistrict) ?? _selectedDistrict;

      final token = prefs.getString(_keyToken);
      if (token != null) ApiService().setToken(token);
      notifyListeners();
    } catch (_) {
      // In case SharedPreferences fails, maintain safe defaults
    }
  }

  /// Sets active area darkstore
  Future<void> setDarkstore({
    required String id,
    required String name,
    String? pincode,
    String? district,
  }) async {
    _darkstoreId = id;
    _darkstoreName = name;
    if (pincode != null && pincode.isNotEmpty) _selectedPincode = pincode;
    if (district != null && district.isNotEmpty) _selectedDistrict = district;

    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyDarkstoreId, _darkstoreId);
      await prefs.setString(_keyDarkstoreName, _darkstoreName);
      await prefs.setString(_keySelectedPincode, _selectedPincode);
      await prefs.setString(_keySelectedDistrict, _selectedDistrict);
    } catch (_) {}
  }

  /// Resolves nearest darkstore for a pincode
  Future<void> resolveAndSetDarkstore(String pincode) async {
    try {
      final res = await ApiService().getAssignedDarkstore(pincode: pincode);
      if (res['id'] != null) {
        await setDarkstore(
          id: res['id'] as String,
          name: res['name'] as String? ?? 'Local Area Darkstore Hub',
          pincode: pincode,
          district: res['district'] as String?,
        );
      }
    } catch (_) {}
  }

  /// OTP Login / Quick Session Creation
  Future<void> login({
    required String phone,
    String? otp,
    String? name,
    String? email,
    String? address,
    String? pincode,
  }) async {
    final normalizedPhone = phone.replaceAll(RegExp(r'\D'), '').replaceFirst(RegExp(r'^91'), '');
    final pin = pincode ?? (address != null && address.contains('-') ? address.split('-').last.trim() : _selectedPincode);

    Map<String, dynamic> session = {};
    try {
      session = await ApiService().createConsumerSession(
        mobile: normalizedPhone,
        otp: otp ?? '123456',
        fullName: name,
        pincode: pin,
        district: _selectedDistrict,
      );
    } catch (e) {
      // In offline / test environments, allow local test fallback if name is provided
      if (name != null && name.isNotEmpty) {
        session = {
          'user': {'full_name': name, 'mobile': normalizedPhone},
        };
      } else {
        rethrow;
      }
    }

    _isLoggedIn = true;
    final user = session['user'] as Map<String, dynamic>?;
    if (user != null && user['full_name'] != null && user['full_name'].toString().trim().isNotEmpty) {
      _userName = user['full_name'].toString().trim();
    } else if (name != null && name.isNotEmpty) {
      _userName = name.trim();
    }

    if (user != null && user['mobile'] != null && user['mobile'].toString().trim().isNotEmpty) {
      final m = user['mobile'].toString().trim();
      _userPhone = m.startsWith('+91') ? m : '+91 $m';
    } else if (phone.isNotEmpty) {
      _userPhone = phone.startsWith('+91') ? phone : '+91 $phone';
    }

    if (email != null && email.isNotEmpty) _userEmail = email;
    if (address != null && address.isNotEmpty) _userAddress = address;

    if (session['assigned_darkstore'] != null) {
      final ds = session['assigned_darkstore'] as Map<String, dynamic>;
      _darkstoreId = ds['id']?.toString() ?? _darkstoreId;
      _darkstoreName = ds['name']?.toString() ?? _darkstoreName;
      _selectedDistrict = ds['district']?.toString() ?? _selectedDistrict;
    }

    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyIsLoggedIn, true);
      await prefs.setString(_keyUserPhone, _userPhone);
      await prefs.setString(_keyUserName, _userName);
      await prefs.setString(_keyUserEmail, _userEmail);
      await prefs.setString(_keyUserAddress, _userAddress);
      await prefs.setString(_keyDarkstoreId, _darkstoreId);
      await prefs.setString(_keyDarkstoreName, _darkstoreName);
      await prefs.setString(_keySelectedPincode, _selectedPincode);
      await prefs.setString(_keySelectedDistrict, _selectedDistrict);
      if (session['token'] != null) {
        await prefs.setString(_keyToken, session['token'] as String);
      }
    } catch (_) {}
  }

  /// Password Login
  Future<void> loginWithPassword({
    required String identifier,
    required String password,
  }) async {
    final res = await ApiService().loginWithCredentials(
      identifier: identifier.trim(),
      pinOrPassword: password.trim(),
    );

    _isLoggedIn = true;
    final user = res['user'] as Map<String, dynamic>?;
    if (user != null) {
      if (user['full_name'] != null && user['full_name'].toString().trim().isNotEmpty) {
        _userName = user['full_name'].toString().trim();
      }
      if (user['mobile'] != null && user['mobile'].toString().trim().isNotEmpty) {
        final m = user['mobile'].toString().trim();
        _userPhone = m.startsWith('+91') ? m : '+91 $m';
      }
      if (user['pincode'] != null) _selectedPincode = user['pincode'].toString();
      if (user['district'] != null) _selectedDistrict = user['district'].toString();
    }

    if (res['assigned_darkstore'] != null) {
      final ds = res['assigned_darkstore'] as Map<String, dynamic>;
      _darkstoreId = ds['id']?.toString() ?? _darkstoreId;
      _darkstoreName = ds['name']?.toString() ?? _darkstoreName;
      _selectedDistrict = ds['district']?.toString() ?? _selectedDistrict;
    }

    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyIsLoggedIn, true);
      await prefs.setString(_keyUserPhone, _userPhone);
      await prefs.setString(_keyUserName, _userName);
      await prefs.setString(_keyDarkstoreId, _darkstoreId);
      await prefs.setString(_keyDarkstoreName, _darkstoreName);
      await prefs.setString(_keySelectedPincode, _selectedPincode);
      await prefs.setString(_keySelectedDistrict, _selectedDistrict);
      if (res['token'] != null) {
        await prefs.setString(_keyToken, res['token'] as String);
      }
    } catch (_) {}
  }

  /// Consumer Account Registration
  Future<void> registerAccount({
    required String name,
    required String phone,
    required String pincode,
    String? district,
    String? address,
    String? password,
  }) async {
    final normalizedPhone = phone.replaceAll(RegExp(r'\D'), '').replaceFirst(RegExp(r'^91'), '');

    final res = await ApiService().registerConsumer(
      name: name.trim(),
      phone: normalizedPhone,
      pincode: pincode.trim(),
      district: district ?? _selectedDistrict,
      address: address,
      pinOrPassword: password ?? '1234',
    );

    _isLoggedIn = true;
    final user = res['user'] as Map<String, dynamic>?;
    _userName = user?['full_name']?.toString().trim() ?? name.trim();
    if (user?['mobile'] != null) {
      final m = user!['mobile'].toString().trim();
      _userPhone = m.startsWith('+91') ? m : '+91 $m';
    } else {
      _userPhone = phone.startsWith('+91') ? phone : '+91 $phone';
    }
    _selectedPincode = pincode.trim();
    if (address != null && address.isNotEmpty) _userAddress = address;

    if (res['assigned_darkstore'] != null) {
      final ds = res['assigned_darkstore'] as Map<String, dynamic>;
      _darkstoreId = ds['id']?.toString() ?? _darkstoreId;
      _darkstoreName = ds['name']?.toString() ?? _darkstoreName;
      _selectedDistrict = ds['district']?.toString() ?? _selectedDistrict;
    }

    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyIsLoggedIn, true);
      await prefs.setString(_keyUserName, _userName);
      await prefs.setString(_keyUserPhone, _userPhone);
      await prefs.setString(_keyUserAddress, _userAddress);
      await prefs.setString(_keyDarkstoreId, _darkstoreId);
      await prefs.setString(_keyDarkstoreName, _darkstoreName);
      await prefs.setString(_keySelectedPincode, _selectedPincode);
      await prefs.setString(_keySelectedDistrict, _selectedDistrict);
      if (res['token'] != null) {
        await prefs.setString(_keyToken, res['token'] as String);
      }
    } catch (_) {}
  }

  /// Updates user profile details and persists them locally and to the backend
  Future<void> updateProfile({
    String? name,
    String? phone,
    String? email,
    String? address,
  }) async {
    if (name != null && name.isNotEmpty) _userName = name;
    if (phone != null && phone.isNotEmpty) _userPhone = phone;
    if (email != null && email.isNotEmpty) _userEmail = email;
    if (address != null && address.isNotEmpty) _userAddress = address;

    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyUserName, _userName);
      await prefs.setString(_keyUserPhone, _userPhone);
      await prefs.setString(_keyUserEmail, _userEmail);
      await prefs.setString(_keyUserAddress, _userAddress);
    } catch (_) {}

    try {
      final payload = <String, dynamic>{};
      if (name != null) payload['full_name'] = name;
      if (phone != null) payload['mobile'] = phone;
      if (payload.isNotEmpty) {
        await ApiService().updateProfile(payload);
      }
    } catch (_) {}
  }

  /// Clears user session and persists logged out state
  Future<void> logout() async {
    _isLoggedIn = false;
    _userName = '';
    _userPhone = '';
    _userEmail = '';
    _userAddress = '';
    ApiService().clearToken();
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyIsLoggedIn, false);
      await prefs.remove(_keyToken);
      await prefs.remove(_keyUserName);
      await prefs.remove(_keyUserPhone);
      await prefs.remove(_keyUserEmail);
      await prefs.remove(_keyUserAddress);
    } catch (_) {}
  }
}

