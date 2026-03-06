import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AuthController extends ChangeNotifier {
  String? _userId;
  String? _userName;
  String? _userEmail;
  String? _userRole;
  bool _isAuthenticated = false;

  String? get userId => _userId;
  String? get userName => _userName;
  String? get userEmail => _userEmail;
  String? get userRole => _userRole;
  bool get isAuthenticated => _isAuthenticated;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _userId = prefs.getString('user_id');
    _userName = prefs.getString('user_name');
    _userEmail = prefs.getString('user_email');
    _userRole = prefs.getString('user_role');
    _isAuthenticated = _userId != null;
    notifyListeners();
  }

  Future<bool> register(String name, String email, String password) async {
    try {
      final baseUrl = dotenv.get('API_BASE_URL', fallback: 'http://localhost:8000');
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'full_name': name,
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Registration Error: $e');
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      final baseUrl = dotenv.get('API_BASE_URL', fallback: 'http://localhost:8000');
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _userId = data['user_id'];
        _userName = data['full_name'];
        _userEmail = data['email'];
        _userRole = data['role'];
        _isAuthenticated = true;

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_id', _userId!);
        await prefs.setString('user_name', _userName!);
        await prefs.setString('user_email', _userEmail!);
        await prefs.setString('user_role', _userRole!);

        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Login Error: $e');
      return false;
    }
  }

  Future<void> logout() async {
    _userId = null;
    _userName = null;
    _userEmail = null;
    _userRole = null;
    _isAuthenticated = false;

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    
    notifyListeners();
  }
}

final authController = AuthController();
