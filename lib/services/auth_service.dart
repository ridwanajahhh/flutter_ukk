import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String baseUrl = 'http://learncode.biz.id/api';

  // -----------------------
  // Helpers
  // -----------------------
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  static Future<void> saveUser(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user', jsonEncode(user));
  }

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.remove('token');
    prefs.remove('user');
  }

  // -----------------------
  // LOGIN
  // -----------------------
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final url = Uri.parse('$baseUrl/login');

    final response = await http.post(
      url,
      headers: {'Accept': 'application/json'},
      body: {
        'username': email,
        'password': password,
      },
    );

    Map<String, dynamic> body = {};
    try {
      body = jsonDecode(response.body);
    } catch (_) {}

    if (response.statusCode == 200) {
      final token = body['token'];
      final user = body['user'];

      if (token != null) {
        await saveToken(token);
        if (user != null) await saveUser(user);
        return {"success": true};
      }

      return {
        "success": false,
        "message": "Token tidak ditemukan di response."
      };
    }

    // Error API
    return {
      "success": false,
      "message": body['message'] ?? "Login gagal"
    };
  }

  // -----------------------
  // REGISTER
  // -----------------------
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final url = Uri.parse('$baseUrl/register');

    final response = await http.post(
      url,
      headers: {'Accept': 'application/json'},
      body: {
        'nama': name,
        'kontak': email,
        'username': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
    );

    Map<String, dynamic> body = {};
    try {
      body = jsonDecode(response.body);
    } catch (_) {}

    if (response.statusCode == 200 || response.statusCode == 201) {
      final token = body['token'];
      final user = body['user'];

      if (token != null) {
        await saveToken(token);
        if (user != null) await saveUser(user);
        return {"success": true};
      }

      return {
        "success": false,
        "message": "Token tidak ditemukan di response."
      };
    }

    if (body['errors'] != null) {
      return {
        "success": false,
        "message": body['errors'].toString()
      };
    }

    return {
      "success": false,
      "message": body['message'] ?? "Register gagal"
    };
  }
}
