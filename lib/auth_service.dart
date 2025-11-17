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

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final token = data["token"] ??
            data["data"]?["token"] ??
            data["data"]?["access_token"];

        final user = data["user"] ??
            data["data"]?["user"] ??
            data["data"] ??
            {};

        final userId = user["id"];
        final userName = user["name"] ?? user["full_name"] ?? "User";

        if (token == null) {
          throw Exception("Token tidak ditemukan dalam respons server.");
        }

        // ✅ Simpan semua data session
        await SessionService.saveSession(
          token,
          schoolCode,
          userName: userName,
        );

        if (userId != null) {
          await SessionService.saveUserId(userId.toString());
        } else {
          print("⚠️ userId tidak ditemukan di respons login, ambil dari /me nanti.");
        }

        print("✅ Login berhasil: $userName (ID: $userId)");
        return data;
      } else {
        final message =
            data["message"] ?? "Login gagal (${response.statusCode})";
        throw Exception(message);
      }
    } catch (e) {
      throw Exception("Error login: $e");
    }
  }

  // 🔹 GET USER DETAIL (/me)
  static Future<Map<String, dynamic>?> me() async {
    try {
      final session = await SessionService.getSession();
      if (session == null || session["token"] == null) {
        throw Exception("Session tidak ditemukan atau belum login");
      }

      final token = session["token"];
      final schoolCode = session["schoolCode"] ?? "";

      final response = await http.get(
        Uri.parse("$baseUrl/me"),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
          "X-School-Code": schoolCode,
        },
      );

      print("📥 [AuthService.me] Status: ${response.statusCode}");
      print("📦 Response: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final user = data["data"] ?? {};

        if (user["id"] != null) {
          await SessionService.saveUserId(user["id"].toString());
        }
        if (user["name"] != null) {
          await SessionService.saveUserName(user["name"]);
        }

        return data;
      } else if (response.statusCode == 401) {
        await SessionService.clearSession();
        throw Exception("Sesi habis, silakan login ulang.");
      } else {
        final msg = jsonDecode(response.body)["message"] ?? response.body;
        throw Exception("Gagal ambil data user: $msg");
      }
    } catch (e) {
      throw Exception("Error ambil data user: $e");
    }
  }

  // 🔹 LOGOUT
  static Future<void> logout() async {
    try {
      final session = await SessionService.getSession();
      if (session == null || session["token"] == null) {
        await SessionService.clearSession();
        return;
      }

      final token = session["token"];
      final schoolCode = session["schoolCode"] ?? "";

      final response = await http.post(
        Uri.parse("$baseUrl/logout"),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
          "X-School-Code": schoolCode,
        },
      );

      await SessionService.clearSession();

      if (response.statusCode != 200) {
        print("⚠️ Logout gagal di server: ${response.body}");
      } else {
        print("✅ Logout berhasil");
      }
    } catch (e) {
      await SessionService.clearSession();
      throw Exception("Error logout: $e");
    }
  }
}
