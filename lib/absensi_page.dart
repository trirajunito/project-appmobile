import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'absensi_service.dart';
import 'auth_service.dart';

class AbsensiPage extends StatefulWidget {
  const AbsensiPage({super.key});

  @override
  State<AbsensiPage> createState() => _AbsensiPageState();
}

class _AbsensiPageState extends State<AbsensiPage> {
  String _timeString = '';
  String _dateString = '';
  Timer? _timer;

  File? _fotoMasuk;
  File? _fotoKeluar;
  String? _lokasiMasuk;
  String? _lokasiKeluar;
  String? _waktuMasuk;
  String? _waktuKeluar;

  String? _jadwalMasuk;
  String? _jadwalKeluar;

  String? _fotoMasukUrl;
  String? _fotoKeluarUrl;

  List<dynamic> _attendanceList = [];
  bool _loadingList = false;
  bool _loadingAction = false;

  bool _sudahAbsenMasuk = false;
  bool _sudahAbsenKeluar = false;

  static const String _baseImageHost = "https://app-new.cerdig.com";

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('id_ID', null).then((_) {
      _updateTime();
      _timer = Timer.periodic(const Duration(seconds: 1), (_) => _updateTime());
    });

    _getAttendanceList();
    _getAbsensiHariIni();
  }

  Future<void> _getAbsensiHariIni() async {
    try {
      final data = await AbsensiService.getAbsensiHariIni();
      if (data != null && data is Map<String, dynamic>) {
        setState(() {
          _waktuMasuk = data["actual_check_in"] ?? data["check_in"];
          _waktuKeluar = data["actual_check_out"] ?? data["check_out"];

          _fotoMasukUrl = (data["image_check_in"] ?? data["image"])?.toString();
          _fotoKeluarUrl = (data["image_check_out"] ?? data["image"])?.toString();
        });
      }
      debugPrint("✅ Absensi hari ini: $_waktuMasuk - $_waktuKeluar");
    } catch (e) {
      debugPrint("⚠️ Gagal ambil absensi hari ini: $e");
    }
  }

  void _updateTime() {
    final now = DateTime.now();
    setState(() {
      _timeString = DateFormat('HH:mm:ss').format(now);
      _dateString = DateFormat("EEEE, dd MMMM yyyy", "id_ID").format(now);
    });
  }

  Future<void> _getAttendanceList() async {
    setState(() => _loadingList = true);
    try {
      final userData = await AuthService.me();
      final user = userData?["data"] ?? userData;
      final userId = user?["id"];

      if (userId == null) {
        setState(() {
          _attendanceList = [];
          _sudahAbsenMasuk = false;
          _sudahAbsenKeluar = false;
        });
        return;
      }

      final now = DateTime.now();
      final today = DateFormat('EEEE', 'en_US').format(now).toLowerCase();
      _jadwalMasuk = user?["check_in_$today"];
      _jadwalKeluar = user?["check_out_$today"];

      final dateToday = DateFormat('yyyy-MM-dd').format(now);
      final data = await AbsensiService.getList(
        userId: userId,
        dateStart: dateToday,
        dateEnd: dateToday,
      );

      if (data is List && data.isNotEmpty) {
        final item = data.first;

        final checkInRaw = item["actual_check_in"] ?? item["check_in"];
        final checkOutRaw = item["actual_check_out"] ?? item["check_out"];

        final lokasiIn = item["location_check_in"] ?? item["location"];
        final lokasiOut = item["location_check_out"] ?? item["location_check_out"];

        final fotoIn = item["image_check_in"] ??
            item["image"] ??
            item["image_in"] ??
            item["foto_masuk"] ??
            item["foto"];
        final fotoOut = item["image_check_out"] ??
            item["image_out"] ??
            item["foto_keluar"] ??
            item["foto_out"];

        setState(() {
          _attendanceList = data;
          _waktuMasuk = checkInRaw;
          _waktuKeluar = checkOutRaw;
          _lokasiMasuk = lokasiIn;
          _lokasiKeluar = lokasiOut;

          _sudahAbsenMasuk = (checkInRaw != null && checkInRaw.toString().isNotEmpty);
          _sudahAbsenKeluar = (checkOutRaw != null && checkOutRaw.toString().isNotEmpty);

          _fotoMasukUrl = fotoIn?.toString();
          _fotoKeluarUrl = fotoOut?.toString();
        });
      } else {
        setState(() {
          _attendanceList = [];
          _sudahAbsenMasuk = false;
          _sudahAbsenKeluar = false;
          _waktuMasuk = null;
          _waktuKeluar = null;
          _fotoMasukUrl = null;
          _fotoKeluarUrl = null;
        });
      }
    } catch (e) {
      debugPrint("❌ Gagal ambil list absensi: $e");
    } finally {
      setState(() => _loadingList = false);
    }
  }

  String _formatLocalTime(String? timeString) {
    if (timeString == null || timeString.isEmpty) return '-';
    try {
      final parsed = DateTime.tryParse(timeString);
      if (parsed != null) {
        final local = parsed.isUtc ? parsed.toLocal() : parsed;
        return DateFormat('HH:mm:ss').format(local);
      }

      final maybeTime = DateFormat("HH:mm:ss").parseLoose(timeString);
      return DateFormat('HH:mm:ss').format(maybeTime);
    } catch (_) {
      return timeString;
    }
  }

  DateTime? _parseTimeToDateTimeForComparison(String? timeString) {
    if (timeString == null || timeString.isEmpty) return null;
    try {
      final parsed = DateTime.tryParse(timeString);
      if (parsed != null) return parsed;

      final t = DateFormat("HH:mm:ss").parseLoose(timeString);
      final now = DateTime.now();
      return DateTime(now.year, now.month, now.day, t.hour, t.minute, t.second);
    } catch (_) {
      return null;
    }
  }

  Future<void> _ambilAbsensi(bool isMasuk) async {
    if (_loadingAction) return;
    setState(() => _loadingAction = true);

    try {
      // cek rule 1 jam hanya kalau absen keluar
      if (!isMasuk && _waktuMasuk != null) {
        final waktuMasukDt = _parseTimeToDateTimeForComparison(_waktuMasuk);
        if (waktuMasukDt != null) {
          final sekarang = DateTime.now();
          final durasi = sekarang.difference(waktuMasukDt);
          if (durasi.inMinutes < 60) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Absen gagal, kamu belum masuk sejam."),
                  backgroundColor: Colors.orange,
                ),
              );
            }
            setState(() => _loadingAction = false);
            return;
          }
        }
      }

      final result = await AbsensiService.ambilFotoDanLokasi();
      if (result == null) {
        setState(() => _loadingAction = false);
        return;
      }

      final type = isMasuk ? "in" : "out";
      final response = await AbsensiService.checkInOut(
        type: type,
        latitude: result["latitude"],
        longitude: result["longitude"],
        lokasi: result["lokasi"],
        fotoBase64: result["foto_base64"],
      );

      // setelah kirim, refresh data
      await _getAttendanceList();
      await _getAbsensiHariIni();

      String message = "Absensi ${isMasuk ? "Masuk" : "Keluar"} berhasil.";
      Color color = Colors.green;

      if (response is Map && response["message"] != null) {
        message = response["message"];
        if (message.toLowerCase().contains("gagal") ||
            message.toLowerCase().contains("belum")) {
          color = Colors.red;
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: color),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Gagal kirim absensi: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loadingAction = false);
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
      backgroundColor: const Color(0xFFE9F2FF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.8,
        centerTitle: true,
        automaticallyImplyLeading: true,
        title: Image.asset("assets/logo-cerdig.png", height: 120),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await _getAttendanceList();
          await _getAbsensiHariIni();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _buildTanggalDanWaktu(),
              const SizedBox(height: 25),
              if (!_sudahAbsenMasuk)
                _buildAbsenCard(
                  title: "Absensi Masuk",
                  buttonText: "Masuk",
                  color: Colors.blueAccent,
                  onPressed: () => _ambilAbsensi(true),
                )
              else if (!_sudahAbsenKeluar)
                _buildAbsenCard(
                  title: "Absensi Keluar",
                  buttonText: "Keluar",
                  color: Colors.redAccent,
                  onPressed: () => _ambilAbsensi(false),
                )
              else
                _buildSudahAbsenCard(),
              const SizedBox(height: 20),
              _buildListAbsensiSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTanggalDanWaktu() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: const [
              BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.calendar_today, color: Colors.redAccent, size: 18),
              const SizedBox(width: 8),
              Text(
                _dateString,
                style: const TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 30),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
            ],
          ),
          child: Text(
            _timeString,
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              "Absen Masuk : ${_jadwalMasuk ?? '-'}",
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
            const SizedBox(height: 4),
            Text(
              "Absen Keluar : ${_jadwalKeluar ?? '-'}",
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAbsenCard({
    required String title,
    required String buttonText,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: _fotoMasukUrl != null && title.toLowerCase().contains("masuk")
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      _fixUrl(_fotoMasukUrl),
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.person, size: 70, color: Colors.black87),
                    ),
                  )
                : const Icon(Icons.person, size: 70, color: Colors.black87),
          ),
          const SizedBox(height: 20),
          Text(
            "Kamu belum absensi $buttonText",
            style: const TextStyle(fontSize: 15, color: Colors.black87),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: 150,
            height: 45,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: _loadingAction ? null : onPressed,
              child: _loadingAction
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(
                      buttonText,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSudahAbsenCard() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 40),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.check_circle, color: Colors.green),
          SizedBox(width: 10),
          Text(
            "Kamu sudah menyelesaikan absen hari ini!",
            style: TextStyle(
              color: Colors.green,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  /// perbaikan: gunakan host .com dan pastikan url valid
  String _fixUrl(String? url) {
    if (url == null || url.isEmpty) return "";
    final trimmed = url.trim();
    if (trimmed.startsWith("http")) return trimmed;
    var path = trimmed;
    // hapus slash di depan jika ada
    if (path.startsWith('/')) path = path.substring(1);
    // beberapa kemungkinan path: storage/..., uploads/..., absensi/...
    return "$_baseImageHost/$path";
  }

  Widget _buildListAbsensiSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Riwayat Absensi Hari Ini",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          if (_loadingList)
            const Center(child: CircularProgressIndicator())
          else if (_attendanceList.isEmpty)
            const Text("Belum ada data absensi hari ini.")
          else
            ListView.builder(
              itemCount: _attendanceList.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context, index) {
                final item = _attendanceList[index];
                final checkIn = _formatLocalTime(item["check_in"] ?? item["actual_check_in"]);
                final checkOut = _formatLocalTime(item["check_out"] ?? item["actual_check_out"]);
                final lokasiIn = item["location_check_in"] ?? item["location"] ?? "-";
                final lokasiOut = item["location_check_out"] ?? item["location"] ?? "-";

                final fotoMasuk = (item["image_check_in"] ??
                        item["image"] ??
                        item["foto_masuk"] ??
                        item["image_in"])
                    ?.toString();
                final fotoKeluar = (item["image_check_out"] ??
                        item["image_out"] ??
                        item["foto_keluar"] ??
                        item["image_out"])
                    ?.toString();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ListTile(
                      leading: const Icon(Icons.login, color: Colors.green),
                      title: Text("Masuk: $checkIn"),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("📍 $lokasiIn"),
                          const SizedBox(height: 6),
                          if (fotoMasuk != null && fotoMasuk.isNotEmpty)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                _fixUrl(fotoMasuk),
                                width: 120,
                                height: 120,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(Icons.broken_image, size: 60, color: Colors.grey),
                              ),
                            ),
                        ],
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.logout, color: Colors.red),
                      title: Text("Keluar: $checkOut"),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("📍 $lokasiOut"),
                          const SizedBox(height: 6),
                          if (fotoKeluar != null && fotoKeluar.isNotEmpty)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                _fixUrl(fotoKeluar),
                                width: 120,
                                height: 120,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(Icons.broken_image, size: 60, color: Colors.grey),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const Divider(),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}
