import 'dart:convert';
import 'dart:io';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class AbsensiService {
  static final ImagePicker _picker = ImagePicker();

  // Ambil foto + lokasi + waktu dalam 1 langkah
  static Future<Map<String, dynamic>?> ambilFotoDanLokasi() async {
    try {
      // 1️⃣ Pastikan lokasi aktif & izin diberikan
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw "GPS tidak aktif";
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw "Izin lokasi ditolak";
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw "Izin lokasi ditolak permanen";
      }

      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      final lat = pos.latitude;
      final long = pos.longitude;

      final response = await http.get(
        Uri.parse("https://app-new.cerdig.com/api/geolocations-detail?lat=$lat&long=$long"),
        headers: {
          "Accept": "application/json",
          "X-School-Code": "S4SS",
        },
      );

      String lokasi = "Lokasi tidak ditemukan";
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        lokasi = data["data"]?["name"] ?? lokasi;
      }

      // 4️⃣ Buka kamera sekali
      final pickedFile = await _picker.pickImage(source: ImageSource.camera);
      if (pickedFile == null) return null;

      // 5️⃣ Simpan hasil ke map
      return {
        "foto": File(pickedFile.path),
        "lokasi": lokasi,
        "waktu": DateFormat("HH:mm:ss", "id_ID").format(DateTime.now()),
      };
    } catch (e) {
      print("❌ Error ambil foto dan lokasi: $e");
      return null;
    }
  }
}
