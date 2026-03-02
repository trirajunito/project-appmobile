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

    _refreshAll();
  }

  Future<void> _refreshAll() async {
    await _getAttendanceList();
  }

  void _updateTime() {
    final now = DateTime.now();
    setState(() {
      _timeString = DateFormat('HH:mm:ss').format(now);
      _dateString = DateFormat("EEEE, dd MMMM yyyy", "id_ID").format(now);
    });
  }

  bool _isValid(String? t) {
    if (t == null) return false;
    if (t.trim().isEmpty) return false;
    if (t == "00:00:00") return false;

    try {
      DateFormat("HH:mm:ss").parseLoose(t);
      return true;
    } catch (_) {
      return false;
    }
  }

 Future<void> _getAttendanceList() async {
  setState(() => _loadingList = true);

  try {
    final me = await AuthService.me();
    final user = me?["data"] ?? me;
    final userId = user?["id"];

    print("ME RESPONSE: $me");

    if (userId == null) {
      setState(() {
        _loadingList = false;
        _attendanceList = [];
      });
      debugPrint("ERROR: userId null → hentikan loading");
      return;
    }

    final now = DateTime.now();
    final today = DateFormat('yyyy-MM-dd').format(now);
    final dayName = DateFormat('EEEE', 'en_US').format(now).toLowerCase();

    _jadwalMasuk = user["check_in_$dayName"];
    _jadwalKeluar = user["check_out_$dayName"];

    final data = await AbsensiService.getList(
      userId: userId,
      dateStart: today,
      dateEnd: today,
    );

    // --- FILTER tambahan: pastikan record memang 'lokal' untuk hari ini ---
    List<Map<String, dynamic>> filtered = [];

    if (data is List && data.isNotEmpty) {
      for (final e in data) {
        if (e is Map<String, dynamic>) {
          // Preferensi: gunakan created_at jika ada, fallback ke date field
          final createdAtRaw = e["created_at"] ?? e["date"];
          bool keep = false;

          if (createdAtRaw != null) {
            try {
              // Jika created_at seperti "2025-11-27T03:14:13.000000Z" atau "2025-11-27"
              DateTime parsed;
              final s = createdAtRaw.toString();
              if (s.contains("T")) {
                parsed = DateTime.parse(s).toLocal(); // parse UTC/ISO -> local
              } else {
                // date-only -> parse as local date
                parsed = DateFormat("yyyy-MM-dd").parseLoose(s);
              }

              final parsedDateStr = DateFormat('yyyy-MM-dd').format(parsed);
              // Hanya terima kalau tanggal lokal sama dengan today
              if (parsedDateStr == today) {
                // Optional: juga pastikan jarak waktunya tidak terlalu jauh (heuristic)
                final diffHours = now.difference(parsed).inHours.abs();
                if (diffHours <= 12) {
                  keep = true;
                } else {
                  // kalau terlalu jauh (>12 jam) kemungkinan timezone mismatch/record lama
                  keep = false;
                }
              }
            } catch (_) {
              // parsing gagal -> abaikan record itu (lebih aman)
              keep = false;
            }
          }

          if (keep) {
            filtered.add(Map<String, dynamic>.from(e));
          }
        }
      }
    }

    // jika filtered kosong -> tidak ada absen hari ini
    if (filtered.isEmpty) {
      setState(() {
        _attendanceList = [];
        _sudahAbsenMasuk = false;
        _sudahAbsenKeluar = false;
        _waktuMasuk = null;
        _waktuKeluar = null;
        _fotoMasukUrl = null;
        _fotoKeluarUrl = null;
      });
      return;
    }

    // gunakan record pertama dari filtered
    final item = filtered.first;

    String? inTime = _isValid(item["check_in"]) ? item["check_in"] : null;
    String? outTime = _isValid(item["check_out"]) ? item["check_out"] : null;

    setState(() {
      _attendanceList = filtered;
      _waktuMasuk = inTime;
      _waktuKeluar = outTime;
      _lokasiMasuk = item["location_check_in"];
      _lokasiKeluar = item["location_check_out"];
      _fotoMasukUrl = item["image_check_in"];
      _fotoKeluarUrl = item["image_check_out"];
      _sudahAbsenMasuk = inTime != null;
      _sudahAbsenKeluar = outTime != null;
    });
  } catch (e) {
    debugPrint("Error list: $e");
  } finally {
    setState(() => _loadingList = false);
  }
}

  Future<void> _ambilAbsensi(bool isMasuk) async {
    if (_loadingAction) return;
    setState(() => _loadingAction = true);

    try {
      final capture = await AbsensiService.ambilFotoDanLokasi();
      if (capture == null) {
        throw "Gagal mengambil foto atau lokasi";
      }

      final type = isMasuk ? "in" : "out";
      final response = await AbsensiService.checkInOut(
        type: type,
        latitude: capture["latitude"],
        longitude: capture["longitude"],
        lokasi: capture["lokasi"],
        fotoBase64: capture["foto_base64"],
      );

      print("==== RESPONSE ABSEN ====");
      print(response);

      // Jika server gagal → hentikan loading & tampilkan pesan
      if (response["success"] != true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response["message"] ?? "Gagal absen")),
        );
        return;
      }

      final now = DateFormat("HH:mm:ss").format(DateTime.now());
      final data = response["data"] ?? {};

      setState(() {
        if (isMasuk) {
          _sudahAbsenMasuk = true;
          _waktuMasuk = data["time"] ?? now;
          _fotoMasukUrl = data["image_check_in"];
        } else {
          _sudahAbsenKeluar = true;
          _waktuKeluar = data["time"] ?? now;
          _fotoKeluarUrl = data["image_check_out"];
        }
      });

      await _getAttendanceList();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response["message"] ?? "Absensi berhasil"),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal absen: $e"), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _loadingAction = false);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _fixUrl(String? url) {
    if (url == null || url.isEmpty) return "";
    if (url.startsWith("http")) return url;
    return "$_baseImageHost/${url.replaceFirst("/", "")}";
  }

  // ---------------------------
  // Helper: aman untuk menampilkan waktu
  // menerima nilai "HH:mm:ss" atau null / invalid => mengembalikan "-"
  // ---------------------------
  String formatTime(dynamic time) {
    if (time == null) return "-";
    final s = time.toString().trim();
    if (s.isEmpty) return "-";
    if (s == "-" || s == "00:00:00") return "-";

    try {
      // jika backend sudah mengirim "HH:mm" atau "HH:mm:ss", coba parse dengan kedua format
      if (s.length <= 5) {
        // kemungkinan "HH:mm"
        final parsed = DateFormat("HH:mm").parseLoose(s);
        return DateFormat("HH:mm").format(parsed);
      } else {
        final parsed = DateFormat("HH:mm:ss").parseLoose(s);
        return DateFormat("HH:mm").format(parsed);
      }
    } catch (_) {
      return "-";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE9F2FF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.8,
        centerTitle: true,
        title: Image.asset("assets/logo-cerdig.png", height: 120),
      ),
      body: RefreshIndicator(
        onRefresh: _refreshAll,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
          child: Column(
            children: [
              _buildHeader(),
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
              _buildRiwayat(),
            ],
          ),
        ),
      ),
    );
  }

Widget _buildHeader() {
  return Column(
    children: [
      Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: _box,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.calendar_month, color: Colors.redAccent),
            const SizedBox(width: 8),
            Text(
              _dateString,
              style: const TextStyle(
                color: Colors.redAccent,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),

      const SizedBox(height: 20),

      // JAM LEBIH BESAR DAN TEBAL
      Container(
        padding: const EdgeInsets.symmetric(vertical: 25),
        decoration: _box,
        child: Text(
          _timeString,
          style: const TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
      ),

      const SizedBox(height: 10),

     // Jadwal Masuk & Keluar
Text(
  "Absen Masuk : ${formatTime(_jadwalMasuk) == "-" ? "07:00" : formatTime(_jadwalMasuk)}",
  style: const TextStyle(fontSize: 15),
),
Text(
  "Absen Keluar : ${formatTime(_jadwalKeluar) == "-" ? "14:00" : formatTime(_jadwalKeluar)}",
  style: const TextStyle(fontSize: 15),
),

    ],
  );
}

  BoxDecoration get _box => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))
        ],
      );

Widget _buildAbsenCard({
  required String title,
  required String buttonText,
  required Color color,
  required VoidCallback onPressed,
}) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
    decoration: _box,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Title
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),

        const SizedBox(height: 18),

        // Icon User
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.person,
            size: 70,
            color: Colors.black45,
          ),
        ),

        const SizedBox(height: 16),

        // Subtext
        Text(
          "Kamu belum absensi $buttonText",
          style: const TextStyle(
            fontSize: 14.5,
            color: Colors.black87,
          ),
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: 22),

        // Button
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: color,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: _loadingAction ? null : onPressed,
            child: _loadingAction
                ? const CircularProgressIndicator(color: Colors.white)
                : Text(
                    buttonText,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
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
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(vertical: 30),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.check_circle, color: Colors.green),
          SizedBox(width: 10),
          Text("Kamu sudah menyelesaikan absen hari ini!",
              style: TextStyle(color: Colors.green)),
        ],
      ),
    );
  }

 Widget _buildRiwayat() {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
    decoration: _box,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Riwayat Absensi Hari Ini",
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),

        const SizedBox(height: 12),

        if (_loadingList)
          const Center(child: CircularProgressIndicator())
        else if (_attendanceList.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text("Belum ada data absensi."),
          )
        else
          ListView.builder(
            itemCount: _attendanceList.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (_, i) {
              final item = _attendanceList[i];

              final String masuk = formatTime(item["check_in"]);
              final String keluar = formatTime(item["check_out"]);

              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // MASUK
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.login, color: Colors.green, size: 26),
                      title: Text(
                        "Masuk : $masuk",
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("📍 ${item["location_check_in"] ?? "-"}"),
                          if (item["image_check_in"] != null &&
                              item["image_check_in"].toString().isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.network(
                                  _fixUrl(item["image_check_in"]),
                                  width: 110,
                                  height: 110,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 4),

                    // KELUAR
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.logout, color: Colors.red, size: 26),
                      title: Text(
                        "Keluar : $keluar",
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("📍 ${item["location_check_out"] ?? "-"}"),
                          if (item["image_check_out"] != null &&
                              item["image_check_out"].toString().isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.network(
                                  _fixUrl(item["image_check_out"]),
                                  width: 110,
                                  height: 110,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    const Divider(height: 20, thickness: 0.8),
                  ],
                ),
              );
            },
          )
      ],
    ),
  );
}
}