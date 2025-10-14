import 'dart:convert';
import 'dart:io';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'session_service.dart';
import 'auth_service.dart'; 

class AbsensiService {
  static final ImagePicker _picker = ImagePicker();
  static const String baseUrl = "https://app-new.cerdig.com/api";

  // 🟢 Ambil foto & lokasi
  static Future<Map<String, dynamic>?> ambilFotoDanLokasi() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) throw "GPS tidak aktif";

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) throw "Izin lokasi ditolak";
      }
      if (permission == LocationPermission.deniedForever) {
        throw "Izin lokasi ditolak permanen";
      }

      final pickedFileFuture = _picker.pickImage(source: ImageSource.camera);
      final posFuture = Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      final pickedFile = await pickedFileFuture;
      if (pickedFile == null) return null;

      final pos = await posFuture;
      final lat = pos.latitude;
      final long = pos.longitude;
      print("✅ Lokasi GPS: $lat, $long");

      String lokasi = "(${lat.toStringAsFixed(4)}, ${long.toStringAsFixed(4)})";
      final schoolCode = await SessionService.getSchoolCode();

      try {
        final response = await http.get(
          Uri.parse("https://app-new.cerdig.com/api/geolocations-detail?lat=$lat&long=$long"),
          headers: {
            "Accept": "application/json",
            "X-School-Code": schoolCode ?? "",
          },
        );

        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          lokasi = data["data"]?["name"] ?? lokasi;
        }
      } catch (e) {
        print("⚠️ Gagal ambil nama lokasi: $e");
      }

      return {
        "foto": File(pickedFile.path),
        "lokasi": lokasi,
        "latitude": lat,
        "longitude": long,
        "waktu": DateFormat("HH:mm:ss", "id_ID").format(DateTime.now()),
      };
    } catch (e) {
      print("❌ Error ambil foto dan lokasi: $e");
      return null;
    }
  }

  // 🆕 Kirim Check In / Out ke API
  static Future<Map<String, dynamic>> checkInOut({
    required String type, // 'in' atau 'out'
    required double latitude,
    required double longitude,
    required String lokasi,
  }) async {
    try {
      final session = await SessionService.getSession();
      if (session == null) throw "Session tidak ditemukan";

      final token = session["token"];
      final schoolCode = session["schoolCode"];

      final userData = await AuthService.me();
      final userId = userData?["data"]?["id"] ?? userData?["id"];
      if (userId == null) throw "User ID tidak ditemukan";

      final url = Uri.parse("$baseUrl/check-in-out");
      final response = await http.post(
        url,
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
          "X-School-Code": schoolCode ?? "",
        },
        body: jsonEncode({
          "user_id": userId,
          "type": type,
          "latitude": latitude,
          "longitude": longitude,
          "lokasi": lokasi,
        }),
      );

      print("📤 [CheckInOut] Status: ${response.statusCode}");
      print("📦 Response: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception("Gagal absen (${response.statusCode}): ${response.body}");
      }
    } catch (e) {
      print("❌ Error API CheckInOut: $e");
      rethrow;
    }
  }

  // 🧾 Ambil daftar hasil absensi (List)
  static Future<List<dynamic>> getList() async {
    try {
      final session = await SessionService.getSession();
      if (session == null) throw "Session tidak ditemukan";

      final token = session["token"];
      final schoolCode = session["schoolCode"];

      final url = Uri.parse("$baseUrl/attendance/list");
      final response = await http.get(
        url,
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
          "X-School-Code": schoolCode ?? "",
        },
      );

      print("📥 [GetList] Status: ${response.statusCode}");
      print("📦 Response: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data["data"] is List) {
          return data["data"];
        } else {
          return [];
        }
      } else {
        throw Exception("Gagal ambil list absensi: ${response.body}");
      }
    } catch (e) {
      print("❌ Error API GetList: $e");
      rethrow;
    }
  }
}
