import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http_parser/http_parser.dart';

class ApiService {
  // Alamat backend Rupana
  static const String baseUrl = 'https://97wxmzld-5000.asse.devtunnels.ms/api/v1';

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

    // Memperbarui progress pesanan Craftsman
  
  // Memperbarui progress pesanan Craftsman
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

    final url = '$baseUrl/order-progress/$orderId';

    final request = http.MultipartRequest(
      'POST',
      Uri.parse(url),
    );

    request.headers['Authorization'] = 'Bearer $token';

    request.fields['status'] = status;
    request.fields['description'] = description;

    if (image != null) {
      final extension = image.name.split('.').last.toLowerCase();

      MediaType contentType;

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

    print('========== UPDATE ORDER PROGRESS ==========');
    print('URL: $url');
    print('Order ID: $orderId');
    print('Status: $status');
    print('Description: $description');
    print('Image: ${image?.name ?? "Tidak ada gambar"}');

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    print('HTTP STATUS: ${response.statusCode}');
    print('RESPONSE BODY:');
    print(response.body);
    print('===========================================');

    dynamic decodedResponse;

    try {
      decodedResponse = jsonDecode(response.body);
    } catch (e) {
      throw Exception(
        'Backend tidak mengembalikan JSON. '
        'HTTP Status: ${response.statusCode}. '
        'Response: ${response.body.substring(
          0,
          response.body.length > 500 ? 500 : response.body.length,
        )}',
      );
    }

    if (decodedResponse is! Map<String, dynamic>) {
      throw Exception('Format respons backend tidak valid.');
    }

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return decodedResponse;
    }

    throw Exception(
      decodedResponse['message'] ??
          'Gagal memperbarui progress',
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

    // Ambil token dari respons backend
    final token = response['data']['token'];

    // Simpan token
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
}
