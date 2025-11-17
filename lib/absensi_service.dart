import 'dart:convert';
import 'dart:io';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'session_service.dart';

class AbsensiService {
  static final ImagePicker _picker = ImagePicker();
  static const String baseUrl = "https://app-new.cerdig.com/api";
  static const String baseImageUrl = "https://app-new.cerdig.com";
  static DateTime? _lastCheckInTime;

  static Future<Map<String, dynamic>?> ambilFotoDanLokasi() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) throw "GPS tidak aktif";

      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
        if (perm == LocationPermission.denied) throw "Izin lokasi ditolak";
      }
      if (perm == LocationPermission.deniedForever) {
        throw "Izin lokasi ditolak permanen";
      }

      final picked = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
        maxWidth: 800,
        preferredCameraDevice: CameraDevice.front,
      );
      if (picked == null) return null;

      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final lat = pos.latitude;
      final long = pos.longitude;
      String lokasi = "(${lat.toStringAsFixed(4)}, ${long.toStringAsFixed(4)})";

      final schoolCode = await SessionService.getSchoolCode();

      try {
        final res = await http.get(
          Uri.parse("$baseUrl/geolocations-detail?lat=$lat&long=$long"),
          headers: {
            "Accept": "application/json",
            "X-School-Code": schoolCode ?? "",
          },
        );
        if (res.statusCode == 200) {
          final d = jsonDecode(res.body);
          lokasi = d["data"]?["name"] ?? lokasi;
        }
      } catch (_) {}

      final file = File(picked.path);
      final bytes = await file.readAsBytes();
      final base64Foto = base64Encode(bytes);

      return {
        "foto": file,
        "foto_base64": "data:image/jpeg;base64,$base64Foto",
        "latitude": lat,
        "longitude": long,
        "lokasi": lokasi,
      };
    } catch (_) {
      return null;
    }
  }

  static Future<Map<String, dynamic>> checkInOut({
    required String type,
    required double latitude,
    required double longitude,
    required String lokasi,
    required String fotoBase64,
  }) async {
    try {
      final session = await SessionService.getSession();
      final token = session?["token"];
      final schoolCode = session?["schoolCode"];
      final userId = session?["userId"];

      if (token == null || userId == null) {
        throw Exception("Session tidak ditemukan");
      }

      if (fotoBase64.isEmpty) {
        throw Exception("Foto kosong");
      }

      if (type == "out" && _lastCheckInTime != null) {
        final selisih = DateTime.now().difference(_lastCheckInTime!).inMinutes;
        if (selisih < 60) {
          throw Exception("Belum 1 jam dari absen masuk! ($selisih menit)");
        }
      }

      final now = DateTime.now();

      final body = {
        "user_id": userId,
        "date": DateFormat("yyyy-MM-dd").format(now),
        "time": DateFormat("HH:mm:ss").format(now),
        "reason_type": 1,
        "longitude": longitude.toString(),
        "latitude": latitude.toString(),
        "location": lokasi,
        "remarks": type == "in"
            ? "Absen masuk via mobile"
            : "Absen pulang via mobile",
        "via": "mobile",
        "image": fotoBase64,
      };

      final res = await http.post(
        Uri.parse("$baseUrl/check-in-out"),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
          "X-School-Code": schoolCode ?? "",
        },
        body: jsonEncode(body),
      );

      final data = jsonDecode(res.body);

      if (res.statusCode == 200 || res.statusCode == 201) {
        if (type == "in") {
          try {
            _lastCheckInTime =
                DateFormat("HH:mm:ss").parse(data["data"]["time"]);
          } catch (_) {
            _lastCheckInTime = DateTime.now();
          }
        }

        _normalizeImage(data["data"]);

        return {
          "success": true,
          "message": data["message"],
          "data": data["data"],
        };
      }

      return {"success": false, "message": data["message"]};
    } catch (e) {
      return {"success": false, "message": e.toString()};
    }
  }

  static Future<List<dynamic>> getList({
    required int userId,
    required String dateStart,
    required String dateEnd,
  }) async {
    try {
      final session = await SessionService.getSession();
      final token = session?["token"];
      final schoolCode = session?["schoolCode"];

      if (token == null) return [];

      final res = await http.get(
        Uri.parse(
          "$baseUrl/attendances?user_id=$userId&date_start=$dateStart&date_end=$dateEnd",
        ),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
          "X-School-Code": schoolCode ?? "",
        },
      );

      final data = jsonDecode(res.body);

      if (data["data"] is List) {
        final list = List<Map<String, dynamic>>.from(data["data"]);
        for (final item in list) {
          _normalizeImage(item);
        }
        return list;
      }

      return [];
    } catch (_) {
      return [];
    }
  }

  static Future<Map<String, dynamic>> getAbsensiHariIni() async {
    try {
      final session = await SessionService.getSession();
      final userId = session?["userId"];
      final today = DateFormat("yyyy-MM-dd").format(DateTime.now());

      final list = await getList(
        userId: userId,
        dateStart: today,
        dateEnd: today,
      );

      if (list.isEmpty) {
        return {
          "check_in": "-",
          "check_out": "-",
          "image_check_in": null,
          "image_check_out": null,
        };
      }

      final item = list.first;

      return {
        "check_in": item["check_in"] ?? "-",
        "check_out": item["check_out"] ?? "-",
        "image_check_in": item["image_check_in"],
        "image_check_out": item["image_check_out"],
      };
    } catch (_) {
      return {
        "check_in": "-",
        "check_out": "-",
        "image_check_in": null,
        "image_check_out": null,
      };
    }
  }

  static void _normalizeImage(Map item) {
    if (item["check_in_image"] != null && item["image_check_in"] == null) {
      item["image_check_in"] = item["check_in_image"];
    }
    if (item["check_out_image"] != null && item["image_check_out"] == null) {
      item["image_check_out"] = item["check_out_image"];
    }

    _fix(item, "image_check_in");
    _fix(item, "image_check_out");
    _fix(item, "image");
  }

  static void _fix(Map item, String key) {
    if (!item.containsKey(key)) return;
    if (item[key] == null) return;

    String path = item[key].toString().trim();
    if (path.isEmpty) return;
    if (path.startsWith("http")) return;

    path = path.replaceFirst(RegExp(r"^/"), "");
    item[key] = "$baseImageUrl/$path";
  }
}
