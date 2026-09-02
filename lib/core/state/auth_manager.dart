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

  bool _isLoggedIn = false;
  String _userName = 'Saurabh Kulkarni';
  String _userPhone = '+91 98765 43210';
  String _userEmail = 'saurabh@kisansathi.in';
  String _userAddress = '101, Green Vihar Society, Viman Nagar, Pune - 411014';

  bool get isLoggedIn => _isLoggedIn;
  String get userName => _userName;
  String get userPhone => _userPhone;
  String get userEmail => _userEmail;
  String get userAddress => _userAddress;

  /// Initializes auth state from persistent storage
  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _isLoggedIn = prefs.getBool(_keyIsLoggedIn) ?? false;
      _userName = prefs.getString(_keyUserName) ?? _userName;
      _userPhone = prefs.getString(_keyUserPhone) ?? _userPhone;
      _userEmail = prefs.getString(_keyUserEmail) ?? _userEmail;
      _userAddress = prefs.getString(_keyUserAddress) ?? _userAddress;
      final token = prefs.getString(_keyToken);
      if (token != null) ApiService().setToken(token);
      notifyListeners();
    } catch (_) {
      // In case SharedPreferences fails or is in test environment, maintain safe defaults
    }
  }

  /// Sets user as logged in and persists session
  Future<void> login({
    required String phone,
    String? name,
    String? email,
    String? address,
  }) async {
    final normalizedPhone = phone.replaceAll(RegExp(r'\D'), '').replaceFirst(RegExp(r'^91'), '');
    final session = await ApiService().createConsumerSession(
      mobile: normalizedPhone,
      otp: '123456', // Demo OTP; replace with an SMS verification provider in production.
      fullName: name,
      pincode: address?.split('-').first.trim(),
    );
    _isLoggedIn = true;
    if (phone.isNotEmpty) _userPhone = phone.startsWith('+91') ? phone : '+91 $phone';
    if (name != null && name.isNotEmpty) _userName = name;
    if (email != null && email.isNotEmpty) _userEmail = email;
    if (address != null && address.isNotEmpty) _userAddress = address;

    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyIsLoggedIn, true);
      await prefs.setString(_keyUserPhone, _userPhone);
      await prefs.setString(_keyUserName, _userName);
      await prefs.setString(_keyUserEmail, _userEmail);
      await prefs.setString(_keyUserAddress, _userAddress);
      await prefs.setString(_keyToken, session['token'] as String);
    } catch (_) {}
  }

  /// Updates user profile details and persists them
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
  }

  /// Clears user session and persists logged out state
  Future<void> logout() async {
    _isLoggedIn = false;
    ApiService().clearToken();
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyIsLoggedIn, false);
      await prefs.remove(_keyToken);
    } catch (_) {}
  }
}
