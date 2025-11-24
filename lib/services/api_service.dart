import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../models/product.dart';
import 'package:mime/mime.dart';

class ApiService {
  static const String baseUrl = 'http://learncode.biz.id/api';

  static Future<Map<String, dynamic>> login(
      String email, String password) async {
    if (email == 'ridwan@gmail.com' && password == '123456') {
      return {
        'success': true,
        'token': 'mock_token_123',
        'user': {'email': email, 'name': 'Ridwan'},
      };
    } else {
      throw Exception('Invalid credentials');
    }
  }

  static Future<List<Product>> fetchProducts() async {
    // Mock data untuk produk baju dengan gambar lokal yang sudah ada
    final List<Map<String, dynamic>> mockProducts = [
      {
        'id': 1,
        'title': 'Chiki Ways',
        'price': 75000,
        'description':
            'Produk fashion Chiki Ways dengan desain modern dan berkualitas tinggi',
        'category': 'men\'s clothing',
        'image': 'assets/images/saa.jpeg',
        'rating': {'rate': 4.5, 'count': 120}
      },
      {
        'id': 2,
        'title': 'Jetz',
        'price': 125000,
        'description':
            'Koleksi Jetz dengan gaya fashion terkini dan bahan premium',
        'category': 'women\'s clothing',
        'image': 'assets/images/jetz.jpg',
        'rating': {'rate': 4.8, 'count': 85}
      },
      {
        'id': 3,
        'title': 'Chiki',
        'price': 250000,
        'description': 'Produk Chiki dengan desain klasik dan timeless',
        'category': 'men\'s clothing',
        'image': 'assets/images/chiki.jpg',
        'rating': {'rate': 4.3, 'count': 95}
      },
      {
        'id': 4,
        'title': 'Taro',
        'price': 180000,
        'description': 'Koleksi Taro yang cocok untuk berbagai acara',
        'category': 'women\'s clothing',
        'image': 'assets/images/taro.png',
        'rating': {'rate': 4.6, 'count': 67}
      },
      {
        'id': 5,
        'title': 'Fruit',
        'price': 150000,
        'description':
            'Produk Fruit dengan bahan katun premium dan desain stylish',
        'category': 'men\'s clothing',
        'image': 'assets/images/fruit.webp',
        'rating': {'rate': 4.4, 'count': 78}
      },
      {
        'id': 6,
        'title': 'Teh Pucuk',
        'price': 200000,
        'description': 'Koleksi Teh Pucuk dengan desain hangat dan modern',
        'category': 'women\'s clothing',
        'image': 'assets/images/pucuk.png',
        'rating': {'rate': 4.7, 'count': 92}
      },
      {
        'id': 7,
        'title': 'Fruit Stobery',
        'price': 300000,
        'description':
            'Koleksi fashion Fruit Stobery terbaru dengan gaya modern',
        'category': 'fashion',
        'image': 'assets/images/fs.webp',
        'rating': {'rate': 4.9, 'count': 150}
      },
    ];

    // Jika API tersedia, gunakan data dari API, jika tidak gunakan mock data
    try {
      final response = await http.get(Uri.parse('$baseUrl/products'));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Product.fromJson(json)).toList();
      } else {
        // Fallback ke mock data jika API gagal
        return mockProducts.map((json) => Product.fromJson(json)).toList();
      }
    } catch (e) {
      // Fallback ke mock data jika ada error koneksi
      return mockProducts.map((json) => Product.fromJson(json)).toList();
    }
  }

  static Future<Product> createProduct(
      Map<String, dynamic> productData, File? imageFile) async {
    var uri = Uri.parse('$baseUrl/products');
    var request = http.MultipartRequest('POST', uri);

    // Add product data fields
    productData.forEach((key, value) {
      request.fields[key] = value.toString();
    });

    // Add image file if provided
    if (imageFile != null && await imageFile.exists()) {
      final mimeType = lookupMimeType(imageFile.path) ?? 'image/jpeg';
      final mimeSplit = mimeType.split('/');
      request.files.add(await http.MultipartFile.fromPath(
        'image',
        imageFile.path,
        contentType: MediaType(mimeSplit[0], mimeSplit[1]),
      ));
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 201 || response.statusCode == 200) {
      final data = json.decode(response.body);
      return Product.fromJson(data);
    } else {
      throw Exception('Gagal menambahkan produk: ${response.body}');
    }
  }

  static Future<Product> updateProduct(
      int id, Map<String, dynamic> productData, File? imageFile) async {
    var uri = Uri.parse('$baseUrl/products/$id');
    var request = http.MultipartRequest('PUT', uri);

    // Add product data fields
    productData.forEach((key, value) {
      request.fields[key] = value.toString();
    });

    // Add image file if provided
    if (imageFile != null && await imageFile.exists()) {
      final mimeType = lookupMimeType(imageFile.path) ?? 'image/jpeg';
      final mimeSplit = mimeType.split('/');
      request.files.add(await http.MultipartFile.fromPath(
        'image',
        imageFile.path,
        contentType: MediaType(mimeSplit[0], mimeSplit[1]),
      ));
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return Product.fromJson(data);
    } else {
      throw Exception('Gagal mengupdate produk: ${response.body}');
    }
  }

  static Future<bool> deleteProduct(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/products/$id'));
    if (response.statusCode == 200 || response.statusCode == 204) {
      return true;
    } else {
      return false;
    }
  }

  static Future<Map<String, dynamic>> fetchProfile(String token) async {
  final url = Uri.parse('http://10.0.2.2:8000/api/profile');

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
    print('ERROR STATUS: ${response.statusCode}');
    print('RESPONSE: ${response.body}');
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
