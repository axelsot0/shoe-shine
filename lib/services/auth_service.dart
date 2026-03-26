import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import 'api_service.dart';

class AuthService extends ChangeNotifier {
  User? _user;
  String? _token;
  bool _loading = false;

  User? get user => _user;
  String? get token => _token;
  bool get isAuthenticated => _token != null;
  bool get loading => _loading;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('jwt_token');
    final userId = prefs.getString('user_id');
    final email = prefs.getString('user_email');
    final firstName = prefs.getString('user_firstName');
    final lastName = prefs.getString('user_lastName');
    final role = prefs.getString('user_role');

    if (_token != null && userId != null) {
      _user = User(
        id: userId,
        email: email ?? '',
        firstName: firstName ?? '',
        lastName: lastName ?? '',
        role: role ?? '',
      );
    }
    notifyListeners();
  }

  Future<void> register(String email, String firstName, String lastName, String password) async {
    _loading = true;
    notifyListeners();
    try {
      await ApiService.post('/api/auth/register', {
        'email': email,
        'firstName': firstName,
        'lastName': lastName,
        'password': password,
      });
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    _loading = true;
    notifyListeners();
    try {
      final response = await ApiService.post('/api/auth/login', {
        'email': email,
        'password': password,
      });
      return Map<String, dynamic>.from(response);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> verifyOtp(String challengeId, String otp) async {
    _loading = true;
    notifyListeners();
    try {
      final response = await ApiService.post('/api/auth/verify-otp', {
        'challengeId': challengeId,
        'otp': otp,
      });

      _token = response['token'];
      _user = User.fromJson(response['user']);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('jwt_token', _token!);
      await prefs.setString('user_id', _user!.id);
      await prefs.setString('user_email', _user!.email);
      await prefs.setString('user_firstName', _user!.firstName);
      await prefs.setString('user_lastName', _user!.lastName);
      await prefs.setString('user_role', _user!.role);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _token = null;
    _user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    notifyListeners();
  }
}
