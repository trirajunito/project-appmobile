import 'dart:convert';
import 'package:http/http.dart' as http;

class SchoolService {
  static const String baseUrl = "https://app-new.cerdig.com/api";

  // Fungsi untuk cek sekolah berdasarkan kode
  static Future<Map<String, dynamic>?> getSchoolByCode(String schoolCode) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/school-code"),
        headers: {
          "Accept": "application/json",
          "X-School-Code": schoolCode,
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);

        if (jsonData["success"] == true) {
          return jsonData["data"];
        } else {
          return null;
        }
      } else {
        throw Exception("Failed with status code: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Error: $e");
    }
  }
}
