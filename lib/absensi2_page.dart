import 'package:flutter/material.dart';
import 'dart:io';
import 'absensi_service.dart';

class Absensi2Page extends StatefulWidget {
  const Absensi2Page({super.key});

  @override
  State<Absensi2Page> createState() => _Absensi2PageState();
}

class _Absensi2PageState extends State<Absensi2Page> {
  File? _fotoAbsen;
  bool _loading = false;
  String? _lokasiText;
  String? _namaUser; // ✅ Tambah variabel nama user
  String? _jamAbsen; // ✅ Tambah variabel jam absen
  String? _tipeAbsen; // ✅ Tambah tipe (masuk/keluar)

  // Fungsi ambil foto + lokasi + kirim ke API
  Future<void> _ambilFotoDanLokasi() async {
    setState(() {
      _loading = true;
      _lokasiText = null;
      _namaUser = null;
      _jamAbsen = null;
      _tipeAbsen = null;
    });

    try {
      final hasil = await AbsensiService.ambilFotoDanLokasi();
      if (hasil == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("❌ Gagal mengambil foto atau lokasi.")),
        );
        setState(() => _loading = false);
        return;
      }

      setState(() {
        _fotoAbsen = hasil["foto"];
        _lokasiText = hasil["lokasi"];
      });

      // 🔹 Kirim ke API check in/out
      final response = await AbsensiService.checkInOut(
        type: "in", // ubah ke "out" untuk absen keluar
        latitude: hasil["latitude"],
        longitude: hasil["longitude"],
        lokasi: hasil["lokasi"],
        fotoBase64: hasil["foto_base64"],
      );

      // ✅ Simpan hasil agar bisa ditampilkan
      setState(() {
        _namaUser = response["user_name"] ?? "User";
        _jamAbsen = hasil["waktu"];
        _tipeAbsen = response["data"]?["type"] ?? "in";
      });

      if (response["success"] == true || response["status"] == "success") {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("✅ Absensi berhasil dikirim!")),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("⚠️ Gagal kirim absensi: ${response.toString()}")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal ambil absensi: $e")),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    // Jalankan otomatis setelah 0.6 detik
    Future.delayed(const Duration(milliseconds: 600), _ambilFotoDanLokasi);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Absensi Masuk"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: _loading
              ? const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 12),
                    Text("Sedang memproses absensi..."),
                  ],
                )
              : _fotoAbsen == null
                  ? const Text(
                      "📷 Tidak ada foto diambil.",
                      style: TextStyle(fontSize: 16),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // ✅ Tambah nama user di bagian atas
                        if (_namaUser != null)
                          Text(
                            "Hai, $_namaUser 👋",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        const SizedBox(height: 12),

                        const Text(
                          "✅ Absensi Berhasil Dikirim",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),

                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            _fotoAbsen!,
                            height: 250,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: 12),

                        if (_lokasiText != null)
                          Text(
                            "📍 Lokasi: $_lokasiText",
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.black87,
                            ),
                          ),
                        if (_jamAbsen != null)
                          Text(
                            "🕒 Jam: $_jamAbsen",
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.black87,
                            ),
                          ),
                        if (_tipeAbsen != null)
                          Text(
                            "📌 Tipe: ${_tipeAbsen == 'in' ? 'Masuk' : 'Keluar'}",
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.black87,
                            ),
                          ),

                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          onPressed: _ambilFotoDanLokasi,
                          icon: const Icon(Icons.camera_alt),
                          label: const Text("Ambil Ulang Selfie"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            minimumSize: const Size(180, 45),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ],
                    ),
        ),
      ),
    );
  }
}
