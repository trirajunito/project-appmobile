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
  static bool _isProcessing = false;

  static int? _currentAttendanceId;

  /// Ambil foto dan lokasi (mengembalikan base64 tanpa prefix)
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
          final name = d is Map && d["data"] != null ? d["data"]["name"] : null;
          lokasi = name ?? lokasi;
        }
      } catch (_) {}

      final file = File(picked.path);
      final bytes = await file.readAsBytes();
      final base64Foto = base64Encode(bytes); // TANPA prefix

      return {
        "foto": file,
        "foto_base64": base64Foto, // tanpa data:image... prefix
        "latitude": lat,
        "longitude": long,
        "lokasi": lokasi,
      };
    } catch (e) {
      // Jangan bocorkan error sensitif — kembalikan null untuk caller
      return null;
    }
  }

  /// checkInOut: tetap menggunakan 'type' = "in" atau "out"
  /// tetapi body disesuaikan dengan Postman (field 'image' berisi base64 tanpa prefix)
  static Future<Map<String, dynamic>> checkInOut({
    required String type, // "in" atau "out"
    required double latitude,
    required double longitude,
    required String lokasi,
    required String fotoBase64, // **pastikan tanpa prefix**
  }) async {
    try {
      if (_isProcessing) {
        return {"success": false, "message": "Sedang diproses, mohon tunggu..."};
      }
      _isProcessing = true;

      final session = await SessionService.getSession();
      final token = session?["token"];
      final schoolCode = session?["schoolCode"];
      final userId = session?["userId"];

      if (token == null || userId == null) {
        _isProcessing = false;
        return {"success": false, "message": "Session tidak ditemukan"};
      }

      if (fotoBase64.isEmpty) {
        _isProcessing = false;
        return {"success": false, "message": "Foto kosong"};
      }

      // rule: jika absen pulang harus menunggu 1 jam setelah check-in sebelumnya
      if (type == "out" && _lastCheckInTime != null) {
        final diff = DateTime.now().difference(_lastCheckInTime!).inMinutes;
        if (diff < 60) {
          _isProcessing = false;
          return {
            "success": false,
            "message": "Belum 1 jam dari absen masuk! ($diff menit)"
          };
        }
      }

      final now = DateTime.now().toLocal();
      final dateStr = DateFormat("yyyy-MM-dd").format(now);
      final timeStr = DateFormat("HH:mm:ss").format(now);

      final Map<String, dynamic> body = {
        "user_id": userId,
        "date": dateStr,
        "time": timeStr,
        "reason_type": 1,
        "longitude": longitude.toString(),
        "latitude": latitude.toString(),
        "location": lokasi,
        "remarks": type == "in" ? "Absen masuk via mobile" : "Absen pulang via mobile",
        "via": "mobile",
        "image": "data:image/png;base64,$fotoBase64",
      };

      if (type == "out" && _currentAttendanceId != null) {
        body["check_in_id"] = _currentAttendanceId;
      }

      final res = await http
          .post(
            Uri.parse("$baseUrl/check-in-out"),
            headers: {
              "Accept": "application/json",
              "Content-Type": "application/json",
              "Authorization": "Bearer $token",
              "X-School-Code": schoolCode ?? "",
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15), onTimeout: () {
        _isProcessing = false;
        return http.Response(jsonEncode({"message": "Server lambat / timeout"}), 408);
      });

      // parse response (aman)
      Map<String, dynamic> responseMap = {};
      try {
        final decoded = jsonDecode(res.body);
        responseMap = decoded is Map<String, dynamic> ? decoded : {};
      } catch (_) {
        // ignore parse error, akan ditangani di bawah
      }

      if (res.statusCode == 408) {
        _isProcessing = false;
        return {"success": false, "message": "Koneksi lambat, coba lagi."};
      }

      if (res.statusCode == 200 || res.statusCode == 201) {
        // backend berhasil, simpan _lastCheckInTime jika tipe in
        if (type == "in") {
          _lastCheckInTime = now;
        }

        // jika backend mengembalikan data dengan id, simpan _currentAttendanceId
        final rawData = responseMap["data"];
        if (rawData is Map && rawData["id"] != null) {
          _currentAttendanceId = int.tryParse(rawData["id"].toString());
        }

        _isProcessing = false;
        return {
          "success": true,
          "message": responseMap["message"] ?? "Berhasil",
          "data": responseMap["data"]
        };
      }

      _isProcessing = false;
      return {
        "success": false,
        "message": responseMap["message"] ?? "Gagal, coba lagi."
      };
    } catch (e) {
      _isProcessing = false;
      return {
        "success": false,
        "message": e.toString().replaceAll("Exception:", "").trim()
      };
    }
  }

  static bool _isValidTime(String? t) {
    if (t == null) return false;
    final s = t.trim();
    if (s.isEmpty) return false;

    const invalid = {
      "00:00:00",
      "00:00",
      "1970-01-01 00:00:00",
      "0000-00-00 00:00:00"
    };

    if (invalid.contains(s)) return false;
    if (RegExp(r'^[0:\- ]+$').hasMatch(s)) return false;

    return true;
  }

  /// GET list attendances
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
        Uri.parse("$baseUrl/attendances?user_id=$userId&date_start=$dateStart&date_end=$dateEnd"),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
          "X-School-Code": schoolCode ?? "",
        },
      );

      final decoded = jsonDecode(res.body);
      final rawData = decoded is Map ? decoded["data"] : null;
      if (rawData is! List) return [];

      final list = rawData.map<Map<String, dynamic>>((e) {
        return e is Map<String, dynamic> ? Map<String, dynamic>.from(e) : <String, dynamic>{};
      }).toList();

      for (final item in list) {
        _normalizeImage(item);

        final cin = item["check_in"]?.toString();
        final cout = item["check_out"]?.toString();

        item["check_in"] = _isValidTime(cin) ? cin : null;
        item["check_out"] = _isValidTime(cout) ? cout : null;

        // hide actual fields (optional, sesuai kode lama)
        item["actual_check_in"] = null;
        item["actual_check_out"] = null;
      }

      return list;
    } catch (_) {
      return [];
    }
  }

  /// GET attendance hari ini (mengisi _currentAttendanceId)
  static Future<Map<String, dynamic>> getAbsensiHariIni() async {
    try {
      final session = await SessionService.getSession();
      final userId = session?["userId"];
      final today = DateFormat("yyyy-MM-dd").format(DateTime.now());

      final list = await getList(userId: userId, dateStart: today, dateEnd: today);

      if (list.isEmpty) {
        _currentAttendanceId = null;

        return {
          "check_in": null,
          "check_out": null,
          "image_check_in": null,
          "image_check_out": null,
        };
      }

      final item = list.first;

      if (item["id"] != null) {
        _currentAttendanceId = int.tryParse(item["id"].toString());
      }

      return {
        "check_in": item["check_in"],
        "check_out": item["check_out"],
        "image_check_in": item["image_check_in"],
        "image_check_out": item["image_check_out"],
      };
    } catch (_) {
      return {
        "check_in": null,
        "check_out": null,
        "image_check_in": null,
        "image_check_out": null,
      };
    }
  }

  static void _normalizeImage(Map<String, dynamic> item) {
    if (item == null) return;

    if (item.containsKey("check_in_image") &&
        item["check_in_image"] != null &&
        item["image_check_in"] == null) {
      item["image_check_in"] = item["check_in_image"];
    }

    if (item.containsKey("check_out_image") &&
        item["check_out_image"] != null &&
        item["image_check_out"] == null) {
      item["image_check_out"] = item["check_out_image"];
    }

    _fix(item, "image_check_in");
    _fix(item, "image_check_out");
    _fix(item, "image");
  }

  static void _fix(Map<String, dynamic> item, String key) {
    if (!item.containsKey(key)) return;
    if (item[key] == null) return;

    String path = item[key].toString().trim();
    if (path.isEmpty) return;
    if (path.startsWith("http")) return;

    path = path.replaceFirst(RegExp(r"^/"), "");
    item[key] = "$baseImageUrl/$path";
  }
}
