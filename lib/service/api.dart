import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  
  static const String baseUrl =
      'https://97wxmzld-5000.asse.devtunnels.ms/api/v1';

  // Key untuk menyimpan token
  static const String tokenKey = 'token';

  // Mengirim request POST tanpa autentikasi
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

    final responseData =
        jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return responseData;
    } else {
      throw Exception(
        responseData['message'] ?? 'Terjadi kesalahan',
      );
    }
  }

  // Mengirim request POST dengan autentikasi
  static Future<Map<String, dynamic>> postAuth(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final token = await getToken();

    final response = await http.post(
      Uri.parse('$baseUrl$endpoint'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );

    final responseData =
        jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return responseData;
    } else {
      throw Exception(
        responseData['message'] ?? 'Terjadi kesalahan',
      );
    }
  }

  // Mengirim furniture beserta foto
  static Future<Map<String, dynamic>> postMultipart(
    String endpoint,
    Map<String, String> fields,
    Uint8List imageBytes,
    String fileName,
  ) async {
    final token = await getToken();

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl$endpoint'),
    );

    request.headers['Authorization'] = 'Bearer $token';

    request.fields.addAll(fields);

    request.files.add(
      http.MultipartFile.fromBytes(
        'image',
        imageBytes,
        filename: fileName,
      ),
    );

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    final responseData =
        jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return responseData;
    } else {
      throw Exception(
        responseData['message'] ?? 'Terjadi kesalahan',
      );
    }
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

    final token = response['data']['token'];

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

  // Mengambil data dengan autentikasi
  static Future<Map<String, dynamic>> get(String endpoint) async {
    final token = await getToken();

    final response = await http.get(
      Uri.parse('$baseUrl$endpoint'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final responseData =
        jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return responseData;
    } else {
      throw Exception(
        responseData['message'] ?? 'Terjadi kesalahan',
      );
    }
  }
}
