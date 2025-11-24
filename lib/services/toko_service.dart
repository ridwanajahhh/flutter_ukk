import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class TokoService {
  static const String baseUrl = "http://learncode.biz.id/api";

  static Future<Map<String, dynamic>> tambahToko({
    required String nama,
    required String deskripsi,
    required String whatsapp,
    required String alamat,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null) {
        return {"success": false, "message": "Token tidak ditemukan"};
      }

      final url = Uri.parse("$baseUrl/toko/store");

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({
          "nama": nama,
          "deskripsi": deskripsi,
          "whatsapp": whatsapp,
          "alamat": alamat,
        }),
      );

      print("=== RESPONSE TAMBAH TOKO ===");
      print("Status: ${response.statusCode}");
      print("Body: ${response.body}");

      final resBody = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          "success": true,
          "message": resBody["message"] ?? "Toko berhasil ditambahkan",
          "data": resBody["data"]
        };
      }

      return {
        "success": false,
        "message": resBody["message"] ?? "Gagal menambah toko"
      };
    } catch (e) {
      return {"success": false, "message": "Terjadi kesalahan: $e"};
    }
  }
}
