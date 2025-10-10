import 'dart:convert';
import 'dart:io';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class AbsensiService {
  static final ImagePicker _picker = ImagePicker();

  static Future<Map<String, dynamic>?> ambilFotoDanLokasi() async {
    try {
      // 1️⃣ Pastikan GPS aktif & izin diberikan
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

      // 🟢 Jalankan kamera & lokasi bersamaan biar cepat respon
      final pickedFileFuture = _picker.pickImage(source: ImageSource.camera);
      final posFuture = Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
        timeLimit: const Duration(seconds: 5),
      );

      // Tunggu dua-duanya selesai
      final pickedFile = await pickedFileFuture;
      if (pickedFile == null) return null;

      final pos = await posFuture;
      final lat = pos.latitude;
      final long = pos.longitude;
      print("✅ Lokasi GPS: $lat, $long");

      // 🌐 Ambil nama lokasi dari API (fallback ke koordinat jika gagal)
      String lokasi = "(${lat.toStringAsFixed(4)}, ${long.toStringAsFixed(4)})";
      try {
        final response = await http.get(
          Uri.parse("https://app-new.cerdig.com/api/geolocations-detail?lat=$lat&long=$long"),
          headers: {"Accept": "application/json", "X-School-Code": "S4SS"},
        );

        print("🌐 Status: ${response.statusCode}");
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          lokasi = data["data"]?["name"] ?? lokasi;
        }
      } catch (e) {
        print("⚠️ Gagal ambil nama lokasi: $e");
      }

      // 5️⃣ Simpan hasil akhir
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
