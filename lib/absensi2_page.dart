import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:geolocator/geolocator.dart';
import 'absensi_service.dart'; // penting: biar bisa akses checkInOut
import 'dart:convert';

class Absensi2Page extends StatefulWidget {
  const Absensi2Page({super.key});

  @override
  State<Absensi2Page> createState() => _Absensi2PageState();
}

class _Absensi2PageState extends State<Absensi2Page> {
  File? _fotoAbsen;
  bool _loading = false;
  String? _lokasiText;

  // Fungsi ambil foto + lokasi + kirim ke API
  Future<void> _ambilFotoDanLokasi() async {
    setState(() {
      _loading = true;
      _lokasiText = null;
    });

    try {
      // 🔹 Panggil fungsi ambil foto & lokasi dari service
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
        type: "in", // atau "out" jika ingin absen keluar
        latitude: hasil["latitude"],
        longitude: hasil["longitude"],
        lokasi: hasil["lokasi"],
      );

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
    // Langsung selfie + ambil lokasi + kirim API pas halaman dibuka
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
                        const Text(
                          "✅ Absensi Berhasil Dikirim",
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w600),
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
                            "Lokasi: $_lokasiText",
                            style: const TextStyle(
                                fontSize: 14, color: Colors.black87),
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
