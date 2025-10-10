import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthService {
  static const String baseUrl = "https://app-new.cerdig.com/api";

  // 🔹 LOGIN
  static Future<Map<String, dynamic>?> login({
    required String username,
    required String password,
    required String schoolCode,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/login"),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "X-School-Code": schoolCode, // wajib untuk server Cerdig
        },
        body: jsonEncode({
          "username": username.trim(),
          "password": password.trim(),
        }),
      );

      // Pastikan status sukses 200/201
      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        // tangkap body error agar bisa dilihat di SnackBar
        throw Exception("Login gagal: ${response.body}");
      }
    } catch (e) {
      throw Exception("Error: $e");
    }
  }

  // 🔹 GET USER DETAIL (/me)
  static Future<Map<String, dynamic>?> me({
    required String token,
    required String schoolCode,
  }) async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/me"),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
          "X-School-Code": schoolCode,
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception("Gagal ambil data user: ${response.body}");
      }
    } catch (e) {
      throw Exception("Error ambil data user: $e");
    }
  }

  // 🔹 LOGOUT
  static Future<void> logout(String token, String schoolCode) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/logout"),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
          "X-School-Code": schoolCode,
        },
      );

      if (response.statusCode != 200) {
        throw Exception("Logout gagal: ${response.body}");
      }
    } catch (e) {
      throw Exception("Error logout: $e");
    }
  }
}
