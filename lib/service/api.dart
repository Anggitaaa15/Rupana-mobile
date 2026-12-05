
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // Alamat backend Rupana
  static const String baseUrl =
      'https://97wxmzld-5000.asse.devtunnels.ms/api/v1';

  // Key untuk menyimpan token
  static const String tokenKey = 'token';

  // Mengirim request POST
  static Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl$endpoint'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode(body),
    );

    final responseData = _decodeResponse(response);

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return responseData;
    }

    throw Exception(
      responseData['message'] ?? 'Terjadi kesalahan',
    );
  }

  // Mengirim request GET dengan token autentikasi
  static Future<Map<String, dynamic>> getAuthenticated(
    String endpoint,
  ) async {
    final token = await getToken();

    if (token == null) {
      throw Exception('Token login tidak ditemukan');
    }

    final response = await http.get(
      Uri.parse('$baseUrl$endpoint'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final responseData = _decodeResponse(response);

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return responseData;
    }

    throw Exception(
      responseData['message'] ?? 'Terjadi kesalahan',
    );
  }

  // Mengirim request DELETE dengan token autentikasi
  static Future<Map<String, dynamic>> delete(
    String endpoint,
  ) async {
    final token = await getToken();

    if (token == null) {
      throw Exception('Token login tidak ditemukan');
    }

    final response = await http.delete(
      Uri.parse('$baseUrl$endpoint'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final responseData = _decodeResponse(response);

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return responseData;
    }

    throw Exception(
      responseData['message'] ?? 'Terjadi kesalahan',
    );
  }

  // Mengirim request GET dengan token autentikasi
  static Future<Map<String, dynamic>> get(
    String endpoint,
  ) async {
    return await getAuthenticated(endpoint);
  }

  // Mengirim request PUT dengan token autentikasi
  static Future<Map<String, dynamic>> putAuth(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final token = await getToken();

    if (token == null) {
      throw Exception('Token login tidak ditemukan');
    }

    final response = await http.put(
      Uri.parse('$baseUrl$endpoint'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );

    final responseData = _decodeResponse(response);

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return responseData;
    }

    throw Exception(
      responseData['message'] ?? 'Terjadi kesalahan',
    );
  }

  // Mengirim request PUT multipart untuk upload file
  static Future<Map<String, dynamic>> putMultipart(
    String endpoint,
    Map<String, String> fields, {
    required List<int> imageBytes,
    required String fileName,
  }) async {
    final token = await getToken();

    if (token == null) {
      throw Exception('Token login tidak ditemukan');
    }

    final extension = fileName.split('.').last.toLowerCase();

    late final MediaType contentType;

    switch (extension) {
      case 'jpg':
      case 'jpeg':
        contentType = MediaType('image', 'jpeg');
        break;
      case 'png':
        contentType = MediaType('image', 'png');
        break;
      case 'webp':
        contentType = MediaType('image', 'webp');
        break;
      default:
        throw Exception(
          'Format gambar harus JPEG, PNG, atau WebP',
        );
    }

    final request = http.MultipartRequest(
      'PUT',
      Uri.parse('$baseUrl$endpoint'),
    );

    request.headers['Authorization'] = 'Bearer $token';
    request.fields.addAll(fields);

    request.files.add(
      http.MultipartFile.fromBytes(
        'image',
        imageBytes,
        filename: fileName,
        contentType: contentType,
      ),
    );

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    final responseData = _decodeResponse(response);

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return responseData;
    }

    throw Exception(
      responseData['message'] ?? 'Gagal mengunggah gambar',
    );
  }

  // Mengambil daftar pesanan Craftsman
  static Future<Map<String, dynamic>> getCraftsmanOrders() async {
    return await getAuthenticated('/orders');
  }

  // Mengambil detail pesanan
  static Future<Map<String, dynamic>> getOrderDetail(
    int orderId,
  ) async {
    return await getAuthenticated('/orders/$orderId');
  }

  // Mengambil riwayat progres pesanan
  static Future<Map<String, dynamic>> getOrderProgress(
    int orderId,
  ) async {
    return await getAuthenticated('/order-progress/$orderId');
  }

  // Memperbarui progres pesanan Craftsman
  static Future<Map<String, dynamic>> updateOrderProgress(
    int orderId,
    String status,
    String description, {
    XFile? image,
  }) async {
    final token = await getToken();

    if (token == null) {
      throw Exception('Token login tidak ditemukan');
    }

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/order-progress/$orderId'),
    );

    request.headers['Authorization'] = 'Bearer $token';

    request.fields['status'] = status;
    request.fields['description'] = description;

    if (image != null) {
      final extension = image.name.split('.').last.toLowerCase();

      late final MediaType contentType;

      switch (extension) {
        case 'jpg':
        case 'jpeg':
          contentType = MediaType('image', 'jpeg');
          break;
        case 'png':
          contentType = MediaType('image', 'png');
          break;
        case 'webp':
          contentType = MediaType('image', 'webp');
          break;
        default:
          throw Exception(
            'Format gambar harus JPEG, PNG, atau WebP',
          );
      }

      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          await image.readAsBytes(),
          filename: image.name,
          contentType: contentType,
        ),
      );
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    final responseData = _decodeResponse(response);

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return responseData;
    }

    throw Exception(
      responseData['message'] ?? 'Gagal memperbarui progress',
    );
  }

  // Register
  static Future<Map<String, dynamic>> register(
    String username,
    String email,
    String password,
    String confirmPassword,
  ) async {
    return await post('/auth/register', {
      'username': username,
      'email': email,
      'password': password,
      'confirmPassword': confirmPassword,
    });
  }

  // Login
  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    final response = await post('/auth/login', {
      'email': email,
      'password': password,
    });

    // Mengambil token dari respons backend
    final token = response['data']['token'];

    // Menyimpan token
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(tokenKey, token);

    return response;
  }

  // Mengambil token
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(tokenKey);
  }

  // Logout
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(tokenKey);
  }

  // Mengubah respons HTTP menjadi Map JSON
  static Map<String, dynamic> _decodeResponse(
    http.Response response,
  ) {
    try {
      final decoded = jsonDecode(response.body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      throw Exception('Format respons server tidak valid');
    } on FormatException {
      throw Exception(
        'Server mengembalikan respons yang tidak valid '
        '(HTTP ${response.statusCode})',
      );
    }
  }
}
