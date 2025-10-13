import 'dart:convert';
import 'package:http/http.dart' as http;
import 'session_service.dart';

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
          "X-School-Code": schoolCode,
        },
        body: jsonEncode({
          "username": username.trim(),
          "password": password.trim(),
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);

        // Simpan token ke session
        final token = data["data"]?["token"];
        if (token != null) {
          await SessionService.saveSession(token, schoolCode);
        }

        // Simpan user_id (kalau tersedia di response login)
        final userId = data["data"]?["user"]?["id"];
        if (userId != null) {
          await SessionService.saveUserId(userId.toString());
        }

        return data;
      } else {
        throw Exception("Login gagal: ${response.body}");
      }
    } catch (e) {
      throw Exception("Error login: $e");
    }
  }

  // 🔹 GET USER DETAIL (/me)
  static Future<Map<String, dynamic>?> me() async {
    try {
      final session = await SessionService.getSession();
      if (session == null) throw "Session tidak ditemukan";

      final token = session["token"];
      final schoolCode = session["schoolCode"];

      final response = await http.get(
        Uri.parse("$baseUrl/me"),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
          "X-School-Code": schoolCode ?? "",
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Simpan user_id ke session (agar AbsensiService tahu user siapa)
        final userId = data["data"]?["id"];
        if (userId != null) {
          await SessionService.saveUserId(userId.toString());
        }

        return data;
      } else {
        throw Exception("Gagal ambil data user: ${response.body}");
      }
    } catch (e) {
      throw Exception("Error ambil data user: $e");
    }
  }

  // 🔹 LOGOUT
  static Future<void> logout() async {
    try {
      final session = await SessionService.getSession();
      if (session == null) return;

      final token = session["token"];
      final schoolCode = session["schoolCode"];

      final response = await http.post(
        Uri.parse("$baseUrl/logout"),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
          "X-School-Code": schoolCode ?? "",
        },
      );

      await SessionService.clearSession();

      if (response.statusCode != 200) {
        throw Exception("Logout gagal: ${response.body}");
      }
    } catch (e) {
      throw Exception("Error logout: $e");
    }
  }
}
