import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'absensi_service.dart';
import 'session_service.dart';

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
  String? _lokasiMasuk;
  String? _lokasiKeluar;
  String? _waktuMasuk;
  String? _waktuKeluar;

  // 🆕 Tambahan: list hasil absensi
  List<dynamic> _attendanceList = [];
  bool _loadingList = false;

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('id_ID', null).then((_) {
      _updateTime();
      _timer = Timer.periodic(const Duration(seconds: 1), (_) => _updateTime());
    });

    // 🆕 Ambil data list saat halaman dibuka
    _getAttendanceList();
  }

  // 🆕 Fungsi ambil data absensi list
  Future<void> _getAttendanceList() async {
    setState(() => _loadingList = true);
    try {
      final data = await AbsensiService.getList();
      setState(() => _attendanceList = data);
    } catch (e) {
      print("❌ Gagal ambil list absensi: $e");
    } finally {
      setState(() => _loadingList = false);
    }
  }

  void _updateTime() {
    final now = DateTime.now();
    setState(() {
      _timeString = DateFormat('HH:mm:ss').format(now);
      _dateString = DateFormat("EEEE, dd MMMM yyyy", "id_ID").format(now);
    });
  }

  Future<void> _ambilAbsensi(bool isMasuk) async {
    final result = await AbsensiService.ambilFotoDanLokasi();
    if (result == null) return;

    setState(() {
      if (isMasuk) {
        _fotoMasuk = result["foto"];
        _lokasiMasuk = result["lokasi"];
        _waktuMasuk = result["waktu"];
      } else {
        _fotoKeluar = result["foto"];
        _lokasiKeluar = result["lokasi"];
        _waktuKeluar = result["waktu"];
      }
    });

    try {
      final type = isMasuk ? "in" : "out";
      final res = await AbsensiService.checkInOut(
        type: type,
        latitude: result["latitude"],
        longitude: result["longitude"],
        lokasi: result["lokasi"],
      );
      print("✅ Response API check-in-out: $res");

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Absensi ${isMasuk ? "Masuk" : "Keluar"} berhasil dikirim")),
        );
      }

      // 🆕 Setelah absen sukses, refresh list absensi
      _getAttendanceList();
    } catch (e) {
      print("❌ Gagal kirim absensi: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal kirim absensi: $e")),
        );
      }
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
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        centerTitle: true,
        title: Image.asset("assets/logo-cerdig.png", height: 120),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildHeaderCard(),
            const SizedBox(height: 20),
            _buildAbsensiCard(
              title: "Absensi Masuk",
              foto: _fotoMasuk,
              waktu: _waktuMasuk,
              lokasi: _lokasiMasuk,
              buttonColor: Colors.blue,
              buttonText: "Masuk",
              onPressed: () => _ambilAbsensi(true),
            ),
            const SizedBox(height: 16),
            _buildAbsensiCard(
              title: "Absensi Keluar",
              foto: _fotoKeluar,
              waktu: _waktuKeluar,
              lokasi: _lokasiKeluar,
              buttonColor: Colors.red,
              buttonText: "Keluar",
              onPressed: () => _ambilAbsensi(false),
            ),
            const SizedBox(height: 24),

            // 🆕 Tambahan tampilan list absensi
            _buildListAbsensiSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.calendar_today, color: Colors.red, size: 20),
              const SizedBox(width: 6),
              Text(
                _dateString,
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFFF4F4F4),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                _timeString,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            "Absen Masuk : 07:15",
            style: TextStyle(fontSize: 14, color: Colors.black, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          const Text(
            "Absen Keluar : 17:15",
            style: TextStyle(fontSize: 14, color: Colors.black, fontWeight: FontWeight.bold),
          ),
        ],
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
    String? lokasi,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: const Color(0xFFF4F4F4),
              borderRadius: BorderRadius.circular(12),
            ),
            child: foto != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(foto, fit: BoxFit.cover),
                  )
                : const Center(
                    child: Icon(Icons.person, size: 60, color: Colors.black),
                  ),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            waktu == null
                ? "Kamu belum absensi ${title.split(' ').last.toLowerCase()}"
                : "Sudah absen pada $waktu",
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black87,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          if (lokasi != null) ...[
            const SizedBox(height: 6),
            Text(
              "📍 $lokasi",
              style: const TextStyle(fontSize: 13, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: 16),
          if (waktu == null)
            SizedBox(
              width: 100,
              height: 36,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: buttonColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: onPressed,
                child: Text(
                  buttonText,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // 🆕 Widget untuk tampilkan list hasil absensi
  Widget _buildListAbsensiSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Riwayat Absensi",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),

          if (_loadingList)
            const Center(child: CircularProgressIndicator())
          else if (_attendanceList.isEmpty)
            const Text("Belum ada data absensi.")
          else
            ListView.builder(
              itemCount: _attendanceList.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context, index) {
                final item = _attendanceList[index];
                final status = item["status"] ?? item["type"] ?? "-";
                final date = item["date"] ?? "-";
                final time = item["time"] ?? item["created_at"] ?? "-";
                final location = item["location"] ?? item["lokasi"] ?? "-";

                return ListTile(
                  leading: Icon(
                    status == "in" || status == "check_in"
                        ? Icons.login
                        : Icons.logout,
                    color: status == "in" || status == "check_in"
                        ? Colors.green
                        : Colors.red,
                  ),
                  title: Text("$status pada $time"),
                  subtitle: Text("📅 $date | 📍 $location"),
                );
              },
            ),
        ],
      ),
    );
  }
}
