import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart'; 
import 'dart:async';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

class AbsensiPage extends StatefulWidget {
  const AbsensiPage({super.key});

  @override
  State<AbsensiPage> createState() => _AbsensiPageState();
}

class _AbsensiPageState extends State<AbsensiPage> {
  late String _timeString;
  late String _dateString;
  Timer? _timer;

  File? _fotoMasuk;
  File? _fotoKeluar;
  String? _waktuMasuk;
  String? _waktuKeluar;

  @override
  void initState() {
    super.initState();

    initializeDateFormatting('id_ID', null).then((_) {
      _updateTime();
      _timer = Timer.periodic(
          const Duration(seconds: 1), (Timer t) => _updateTime());
    });
  }

  void _updateTime() {
    final now = DateTime.now();
    setState(() {
      _timeString = DateFormat('HH:mm:ss').format(now);
      _dateString =
          DateFormat("EEEE, dd MMMM yyyy", "id_ID").format(now);
    });
  }

  Future<void> _ambilFoto(bool isMasuk) async {
    final picker = ImagePicker();
    final pickedFile =
        await picker.pickImage(source: ImageSource.camera);

    if (pickedFile != null) {
      setState(() {
        if (isMasuk) {
          _fotoMasuk = File(pickedFile.path);
          _waktuMasuk = DateFormat(
                  "EEEE, dd MMMM yyyy HH:mm:ss", "id_ID")
              .format(DateTime.now());
        } else {
          _fotoKeluar = File(pickedFile.path);
          _waktuKeluar = DateFormat(
                  "EEEE, dd MMMM yyyy HH:mm:ss", "id_ID")
              .format(DateTime.now());
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(0xFFF5F7FA), // abu-abu muda background
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Image.asset(
          "assets/logo-cerdig.png",
          height: 126,
          fit: BoxFit.contain,
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Card tanggal + jam
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                  vertical: 16, horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black12,
                      blurRadius: 6,
                      offset: Offset(0, 3)),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.calendar_today,
                          color: Colors.red, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        _dateString,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _timeString,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Absensi Masuk
            _buildAbsensiCard(
              title: "Absensi Masuk",
              foto: _fotoMasuk,
              waktu: _waktuMasuk,
              buttonText: "Masuk",
              buttonColor: Colors.blue,
              onPressed: () => _ambilFoto(true),
            ),
            const SizedBox(height: 16),

            // Absensi Keluar
            _buildAbsensiCard(
              title: "Absensi Keluar",
              foto: _fotoKeluar,
              waktu: _waktuKeluar,
              buttonText: "Keluar",
              buttonColor: Colors.red,
              onPressed: () => _ambilFoto(false),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAbsensiCard({
    required String title,
    required String buttonText,
    required Color buttonColor,
    required VoidCallback onPressed,
    File? foto,
    String? waktu,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: Offset(0, 3)),
        ],
      ),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          if (foto != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(foto,
                  height: 160, fit: BoxFit.cover),
            )
          else
            const Icon(Icons.person,
                size: 80, color: Colors.grey),

          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold),
          ),

          if (waktu != null) ...[
            const SizedBox(height: 6),
            Text(
              waktu,
              style: const TextStyle(
                  fontSize: 13, color: Colors.black87),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            const Text(
              "MP4C+C28, Benda Baru, Kec. Pamulang, Kota Tangerang Selatan, Banten 15415, Indonesia",
              style: TextStyle(
                  fontSize: 13, color: Colors.black54),
              textAlign: TextAlign.center,
            ),
          ] else ...[
            const SizedBox(height: 6),
            const Text(
              "Kamu belum absensi",
              style: TextStyle(
                  fontSize: 13, color: Colors.black54),
            ),
          ],

          const SizedBox(height: 12),

          // tombol hanya tampil kalau belum absen
          if (waktu == null)
            SizedBox(
              width: 120,
              height: 40,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: buttonColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: onPressed,
                child: Text(buttonText),
              ),
            ),
        ],
      ),
    );
  }
}
