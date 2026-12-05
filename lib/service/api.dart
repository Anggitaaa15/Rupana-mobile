import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';

class ApiService {
  // Alamat backend Rupana
  static const String baseUrl =
      'https://97wxmzld-5000.asse.devtunnels.ms/api/v1';

  // Key untuk menyimpan token
  static const String tokenKey = 'token';

  // Mengirim request POST tanpa autentikasi
  static Future<Map<String, dynamic>> postPublic(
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

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return responseData;
    } else {
      throw Exception(
        responseData['message'] ?? 'Terjadi kesalahan',
      );
    }
  }

  // Mengirim request POST dengan token
  static Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final token = await getToken();

    if (token == null) {
      throw Exception('Token tidak ditemukan. Silakan login kembali.');
    }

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

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return responseData;
    } else {
      throw Exception(
        responseData['message'] ?? 'Terjadi kesalahan',
      );
    }
  }

  // Mengirim request GET dengan token
  static Future<Map<String, dynamic>> get(
    String endpoint,
  ) async {
    final token = await getToken();

    if (token == null) {
      throw Exception('Token tidak ditemukan. Silakan login kembali.');
    }

    final response = await http.get(
      Uri.parse('$baseUrl$endpoint'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final responseData =
        jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return responseData;
    } else {
      throw Exception(
        responseData['message'] ?? 'Terjadi kesalahan',
      );
    }
  }

  // Mengirim request PUT dengan token
  static Future<Map<String, dynamic>> put(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final token = await getToken();

    if (token == null) {
      throw Exception('Token tidak ditemukan. Silakan login kembali.');
    }

    final response = await http.put(
      Uri.parse('$baseUrl$endpoint'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );

    final responseData =
        jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode >= 200 && response.statusCode < 300) {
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

    if (token == null) {
      throw Exception('Token tidak ditemukan. Silakan login kembali.');
    }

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

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return responseData;
    } else {
      throw Exception(
        responseData['message'] ?? 'Terjadi kesalahan',
      );
    }
  }

  // Menentukan MIME type gambar
  static MediaType getImageContentType(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();

    switch (extension) {
      case 'jpg':
      case 'jpeg':
        return MediaType('image', 'jpeg');
      case 'png':
        return MediaType('image', 'png');
      case 'webp':
        return MediaType('image', 'webp');
      default:
        throw Exception('Format gambar tidak didukung');
    }
  }

  // Mengirim data dan gambar (mendukung Uint8List dan XFile)
  static Future<Map<String, dynamic>> postMultipart(
    String endpoint,
    Map<String, String> fields, [
    Object? image,
    String? fileName,
  ]) async {
    final token = await getToken();

    if (token == null) {
      throw Exception('Token tidak ditemukan. Silakan login kembali.');
    }

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl$endpoint'),
    );

    request.headers['Authorization'] = 'Bearer $token';
    request.fields.addAll(fields);

    if (image != null) {
      late Uint8List imageBytes;
      late String actualFileName;

      if (image is Uint8List) {
        imageBytes = image;
        actualFileName = fileName ?? 'image.jpg';
      } else if (image is XFile) {
        imageBytes = await image.readAsBytes();
        actualFileName = image.name;
      } else {
        throw Exception('Format gambar tidak didukung');
      }

      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          imageBytes,
          filename: actualFileName,
          contentType: getImageContentType(actualFileName),
        ),
      );
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    Map<String, dynamic> responseData;

    try {
      responseData =
          jsonDecode(response.body) as Map<String, dynamic>;
    } on FormatException {
      throw Exception(
        'Response bukan JSON. Status: ${response.statusCode}. '
        'Response: ${response.body.substring(
          0,
          response.body.length > 300 ? 300 : response.body.length,
        )}',
      );
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return responseData;
    } else {
      throw Exception(
        responseData['message'] ?? 'Terjadi kesalahan',
      );
    }
  }

  // Mengubah data dan gambar (mendukung Admin dan Customer)
  static Future<Map<String, dynamic>> putMultipart(
    String endpoint,
    Object fieldsOrImage, {
    Uint8List? imageBytes,
    String? fileName,
  }) async {
    final token = await getToken();

    if (token == null) {
      throw Exception('Token tidak ditemukan. Silakan login kembali.');
    }

    final Map<String, String> fields = {};
    Uint8List? selectedBytes = imageBytes;
    String? selectedFileName = fileName;
    XFile? selectedImage;

    if (fieldsOrImage is Map) {
      fieldsOrImage.forEach((key, value) {
        fields[key.toString()] = value.toString();
      });
    } else if (fieldsOrImage is XFile) {
      selectedImage = fieldsOrImage;
    } else {
      throw Exception('Data upload tidak valid');
    }

    if (selectedImage != null) {
      selectedBytes ??= await selectedImage.readAsBytes();
      selectedFileName ??= selectedImage.name;
    }

    final request = http.MultipartRequest(
      'PUT',
      Uri.parse('$baseUrl$endpoint'),
    );

    request.headers['Authorization'] = 'Bearer $token';
    request.fields.addAll(fields);

    if (selectedBytes != null && selectedFileName != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          selectedBytes,
          filename: selectedFileName,
          contentType: getImageContentType(selectedFileName),
        ),
      );
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    final responseData =
        jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode >= 200 && response.statusCode < 300) {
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
    return await postPublic('/auth/register', {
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
    final response = await postPublic('/auth/login', {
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

  // Mengubah data dengan autentikasi
  static Future<Map<String, dynamic>> putAuth(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final token = await getToken();

    if (token == null) {
      throw Exception('Token tidak ditemukan. Silakan login kembali.');
    }

    final response = await http.put(
      Uri.parse('$baseUrl$endpoint'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );

    final responseData =
        jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return responseData;
    } else {
      throw Exception(
        responseData['message'] ?? 'Terjadi kesalahan',
      );
    }
  }

  // Menghapus data dengan autentikasi
  static Future<Map<String, dynamic>> delete(
    String endpoint,
  ) async {
    final token = await getToken();

    if (token == null) {
      throw Exception('Token tidak ditemukan. Silakan login kembali.');
    }

    final response = await http.delete(
      Uri.parse('$baseUrl$endpoint'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final responseData =
        jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return responseData;
    } else {
      throw Exception(
        responseData['message'] ?? 'Terjadi kesalahan',
      );
    }
  }
}