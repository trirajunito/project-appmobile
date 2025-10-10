import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class SchoolService {
  static const String baseUrl = "https://app-new.cerdig.com/api";

  // 🔍 Cek sekolah berdasarkan kode
  static Future<Map<String, dynamic>?> getSchoolByCode(String schoolCode) async {
    final response = await http.post(
      Uri.parse("$baseUrl/school-code"),
      headers: {
        "Accept": "application/json",
        "X-School-Code": schoolCode,
      },
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data["success"] == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('school_code', schoolCode);
      return data["data"];
    } else {
      throw Exception(data["message"] ?? "Sekolah tidak ditemukan");
    }
  }

  // 🔐 Login user
  static Future<Map<String, dynamic>> login(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final schoolCode = prefs.getString('school_code');

    if (schoolCode == null || schoolCode.isEmpty) {
      throw Exception("Kode sekolah tidak ditemukan. Silakan masukkan kode sekolah dulu.");
    }

    final response = await http.post(
      Uri.parse("$baseUrl/login"),
      headers: {
        "Accept": "application/json",
        "Content-Type": "application/json",
        "X-School-Code": schoolCode,
      },
      body: jsonEncode({
        "username": username,
        "password": password,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data["success"] == true) {
      return data;
    } else {
      throw Exception(data["message"] ?? "Login gagal");
    }
  }
}
