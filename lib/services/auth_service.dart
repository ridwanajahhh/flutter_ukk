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
    } catch (_) {
      return {"success": false, "message": "Invalid JSON dari server"};
    }

    print("LOGIN RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      if (body['success'] == true && body['token'] != null) {
        await saveToken(body['token']);
        if (body['user'] != null) await saveUser(body['user']);
        return {"success": true};
      }
    }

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
        'email': email,
        'username': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
    );

    Map<String, dynamic> body = {};
    try {
      body = jsonDecode(response.body);
    } catch (_) {
      return {"success": false, "message": "Invalid JSON dari server"};
    }

    print("REGISTER RESPONSE: ${response.body}");

    // Jika sukses
    if (response.statusCode == 200 || response.statusCode == 201) {
      if (body['token'] != null) {
        await saveToken(body['token']);
        if (body['user'] != null) await saveUser(body['user']);
        return {"success": true};
      }
    }

    // Jika validasi error
    if (body['errors'] != null) {
      String errorMsg = "";

      body['errors'].forEach((key, value) {
        // value bisa berupa list
        for (var msg in value) {
          errorMsg += "$msg\n";
        }
      });

      return {"success": false, "message": errorMsg.trim()};
    }

    return {
      "success": false,
      "message": body['message'] ?? "Register gagal"
    };
  }
}
