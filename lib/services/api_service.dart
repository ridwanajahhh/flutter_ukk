import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';

import '../models/product.dart';

class ApiService {
  static const String baseUrl = 'http://learncode.biz.id/api';

  // =========================================================
  // LOGIN (Mock)
  // =========================================================
  static Future<Map<String, dynamic>> login(
      String email, String password) async {
    if (email == 'ridwan@gmail.com' && password == '123456') {
      return {
        'success': true,
        'token': 'mock_token_123',
        'user': {
          'email': email,
          'name': 'Ridwan',
        },
      };
    } else {
      throw Exception('Invalid credentials');
    }
  }

  // =========================================================
  // FETCH PRODUCTS
  // =========================================================
  static Future<List<Product>> fetchProducts() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/products'));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Product.fromJson(json)).toList();
      }
    } catch (_) {}

    // Fallback mock jika API gagal
    return _mockProducts().map((json) => Product.fromJson(json)).toList();
  }

  // MOCK DATA -----------------------------------------------
  static List<Map<String, dynamic>> _mockProducts() {
    return [
      {
        'id': 1,
        'title': 'Chiki Ways',
        'price': 75000,
        'description':
            'Produk fashion Chiki Ways dengan desain modern dan berkualitas tinggi',
        'category': "men's clothing",
        'image': 'assets/images/saa.jpeg',
        'rating': {'rate': 4.5, 'count': 120}
      },
      {
        'id': 2,
        'title': 'Jetz',
        'price': 125000,
        'description': 'Koleksi Jetz dengan gaya fashion terkini dan bahan premium',
        'category': "women's clothing",
        'image': 'assets/images/jetz.jpg',
        'rating': {'rate': 4.8, 'count': 85}
      },
      {
        'id': 3,
        'title': 'Chiki',
        'price': 250000,
        'description': 'Produk Chiki dengan desain klasik dan timeless',
        'category': "men's clothing",
        'image': 'assets/images/chiki.jpg',
        'rating': {'rate': 4.3, 'count': 95}
      },
      {
        'id': 4,
        'title': 'Taro',
        'price': 180000,
        'description': 'Koleksi Taro yang cocok untuk berbagai acara',
        'category': "women's clothing",
        'image': 'assets/images/taro.png',
        'rating': {'rate': 4.6, 'count': 67}
      },
      {
        'id': 5,
        'title': 'Fruit',
        'price': 150000,
        'description': 'Produk Fruit dengan bahan katun premium dan desain stylish',
        'category': "men's clothing",
        'image': 'assets/images/fruit.webp',
        'rating': {'rate': 4.4, 'count': 78}
      },
      {
        'id': 6,
        'title': 'Teh Pucuk',
        'price': 200000,
        'description': 'Koleksi Teh Pucuk dengan desain hangat dan modern',
        'category': "women's clothing",
        'image': 'assets/images/pucuk.png',
        'rating': {'rate': 4.7, 'count': 92}
      },
      {
        'id': 7,
        'title': 'Fruit Stobery',
        'price': 300000,
        'description': 'Koleksi fashion Fruit Stobery terbaru dengan gaya modern',
        'category': "fashion",
        'image': 'assets/images/fs.webp',
        'rating': {'rate': 4.9, 'count': 150}
      },
    ];
  }

  // =========================================================
  // CREATE PRODUCT
  // =========================================================
  static Future<Product> createProduct(
      Map<String, dynamic> productData, File? imageFile) async {
    final uri = Uri.parse('$baseUrl/products');
    final request = http.MultipartRequest('POST', uri);

    productData.forEach((key, value) {
      request.fields[key] = value.toString();
    });

    // Upload image
    if (imageFile != null && await imageFile.exists()) {
      final mime = lookupMimeType(imageFile.path) ?? 'image/jpeg';
      final type = mime.split('/');

      request.files.add(await http.MultipartFile.fromPath(
        'image',
        imageFile.path,
        contentType: MediaType(type[0], type[1]),
      ));
    }

    final response = await http.Response.fromStream(await request.send());

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Product.fromJson(json.decode(response.body));
    } else {
      throw Exception('Gagal menambahkan produk: ${response.body}');
    }
  }

  // =========================================================
  // UPDATE PRODUCT (PASTI WORK UNTUK LARAVEL)
  // =========================================================
  static Future<Product> updateProduct(
      int id, Map<String, dynamic> productData, File? imageFile) async {
    final uri = Uri.parse('$baseUrl/products/$id?_method=PUT');
    final request = http.MultipartRequest('POST', uri);

    productData.forEach((key, value) {
      request.fields[key] = value.toString();
    });

    // Upload image jika ada
    if (imageFile != null && await imageFile.exists()) {
      final mime = lookupMimeType(imageFile.path) ?? 'image/jpeg';
      final type = mime.split('/');

      request.files.add(await http.MultipartFile.fromPath(
        'image',
        imageFile.path,
        contentType: MediaType(type[0], type[1]),
      ));
    }

    final response = await http.Response.fromStream(await request.send());

    if (response.statusCode == 200) {
      return Product.fromJson(json.decode(response.body));
    } else {
      throw Exception('Gagal mengupdate produk: ${response.body}');
    }
  }

  // =========================================================
  // DELETE PRODUCT — SUDAH DIJAMIN WORK
  // =========================================================
  static Future<bool> deleteProduct(int id) async {
    final url = Uri.parse('$baseUrl/products/$id');
    final response = await http.delete(url);

    print("DELETE STATUS: ${response.statusCode}");
    print("DELETE BODY: ${response.body}");

    return response.statusCode == 200 || response.statusCode == 204;
  }


  static Future<Map<String, dynamic>> fetchProfile(String token) async {
    final url = Uri.parse('$baseUrl/profile');

    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to fetch profile');
    }
  }

  static Future<Map<String, dynamic>> updateProfile(
      String token, Map<String, dynamic> profileData) async {
    final uri = Uri.parse('$baseUrl/profile/update');

    final response = await http.post(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: json.encode(profileData),
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to update profile');
    }
  }
}
