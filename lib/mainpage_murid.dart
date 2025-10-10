import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'absensi_page.dart';
import 'ujian_page.dart';
import 'auth_service.dart';
import 'session_service.dart';
import 'login_page.dart';

class MainPage extends StatefulWidget {
  final String token;
  final String schoolCode;

  const MainPage({
    super.key,
    required this.token,
    required this.schoolCode,
  });

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0;
  final Color primaryColor = const Color(0xFFFF3B30);

  String? userName;
  bool isLoadingUser = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    try {
      final data = await AuthService.me(
        token: widget.token,
        schoolCode: widget.schoolCode,
      );
      setState(() {
        userName = data?["name"] ?? data?["username"] ?? "User";
        isLoadingUser = false;
      });
    } catch (e) {
      setState(() {
        userName = "User";
        isLoadingUser = false;
      });
    }
  }

  /// ✅ Fungsi Logout
  Future<void> _logout() async {
    await SessionService.clearSession(); // hapus token
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),

      // ------------------- APPBAR -------------------
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Image.asset("assets/logo-cerdig.png", height: 126),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none, color: Colors.red),
            onPressed: () {},
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                side: const BorderSide(color: Colors.red),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              onPressed: () {},
              icon: const Icon(Icons.help_outline, color: Colors.red, size: 18),
              label: const Text(
                "Pusat Bantuan",
                style: TextStyle(fontSize: 12, color: Colors.red),
              ),
            ),
          ),

          /// 🔹 Tombol Logout ditambahkan di sini
          IconButton(
            tooltip: "Logout",
            icon: const Icon(Icons.logout, color: Colors.red),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("Konfirmasi Logout"),
                  content:
                      const Text("Apakah Anda yakin ingin keluar dari akun ini?"),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text("Batal"),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text("Logout"),
                    ),
                  ],
                ),
              );

              if (confirm == true) {
                _logout();
              }
            },
          ),
        ],
      ),

      // ------------------- BODY -------------------
      body: Stack(
        children: [
          // Background atas dashboard
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SvgPicture.asset(
              "assets2/bg_dashboard_atas.svg",
              width: MediaQuery.of(context).size.width,
              fit: BoxFit.cover,
              height: 200,
            ),
          ),

          // Konten utama
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ---------- Sapaan User ----------
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    isLoadingUser ? "Memuat data..." : "Hai, $userName 👋",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // ---------- Pengumuman ----------
                _announcementCard(),
                const SizedBox(height: 20),

                // ---------- Menu ----------
                _menuGrid(),
                const SizedBox(height: 20),

                // ---------- Jadwal ----------
                _scheduleCard(),
              ],
            ),
          ),
        ],
      ),

      // ------------------- FAB -------------------
      floatingActionButton: FloatingActionButton(
        backgroundColor: primaryColor,
        shape: const CircleBorder(),
        child: const Icon(Icons.camera_alt, size: 28, color: Colors.white),
        onPressed: () {
          _onItemTapped(2);
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      // ------------------- BOTTOM NAV -------------------
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.red,
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: "E-Materi"),
          BottomNavigationBarItem(icon: Icon(Icons.camera_alt), label: "Absen"),
          BottomNavigationBarItem(icon: Icon(Icons.assignment), label: "Tugas"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profil"),
        ],
      ),
    );
  }

  // ------------------- WIDGETS -------------------

  /// ✅ Bagian Pengumuman - dengan tanggal otomatis
  Widget _announcementCard() {
    final now = DateTime.now();
    final formattedDate =
        "${now.day.toString().padLeft(2, '0')}-${now.month.toString().padLeft(2, '0')}-${now.year}";

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Judul Pengumuman",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              Text(
                formattedDate,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Color(0xFFFF3B30),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              "Pengumuman",
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "Keterangan Singkat Pengumuman",
            style: TextStyle(
              fontSize: 14,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _menuGrid() {
    return Container(
      margin: const EdgeInsets.only(top: 4),
      child: Stack(
        children: [
          Positioned.fill(
            child: SvgPicture.asset(
              "assets2/bg_menu.svg",
              fit: BoxFit.fill,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 2,
              mainAxisSpacing: 2,
              childAspectRatio: 1.2,
              children: [
                _menuItemSvg("Absensi", "assets2/bg_absensi.svg",
                    "assets2/dalem_absensi.svg", () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const AbsensiPage()),
                  );
                }),
                _menuItemSvg("Mapel Absen", "assets2/mapel_absensi.svg",
                    "assets2/dalem_mapel.svg", () {}),
                _menuItemSvg("Jadwal", "assets2/luar_jadwal.svg",
                    "assets2/dalem_jadwal.svg", () {}),
                _menuItemSvg("Informasi", "assets2/bg_informasi.svg",
                    "assets2/dalem_informasi.svg", () {}),
                _menuItemSvg("Ujian/Kuis", "assets2/bg_ujian.svg",
                    "assets2/dalem_ujian.svg", () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const UjianPage()),
                  );
                }),
                _menuItemSvg("Iuran", "assets2/bg_iuran.svg",
                    "assets2/dalem_iuran.svg", () {}),
                _menuItemSvg("E-Dokumen", "assets2/bg_edokumen.svg",
                    "assets2/dalem_edokumen.svg", () {}),
                _menuItemSvg("Catatan", "assets2/bg_catatan.svg",
                    "assets2/dalem_catatan.svg", () {}),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _menuItemSvg(
      String label, String bgAsset, String iconAsset, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SvgPicture.asset(bgAsset, width: 60, height: 60),
              SvgPicture.asset(iconAsset, width: 28, height: 28),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  /// ✅ Bagian Jadwal - dengan tanggal otomatis
  Widget _scheduleCard() {
    final now = DateTime.now();
    final List<String> bulan = [
      "Januari",
      "Februari",
      "Maret",
      "April",
      "Mei",
      "Juni",
      "Juli",
      "Agustus",
      "September",
      "Oktober",
      "November",
      "Desember"
    ];
    final List<String> hari = [
      "Senin",
      "Selasa",
      "Rabu",
      "Kamis",
      "Jumat",
      "Sabtu",
      "Minggu"
    ];
    final formattedDate =
        "${hari[now.weekday - 1]}, ${now.day} ${bulan[now.month - 1]} ${now.year}";

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 3),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            formattedDate,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          _scheduleItem(
              "08.00 - 09.00", "Bahasa Mongolia", "Bpk. Steve Jobs S.Kom"),
          const SizedBox(height: 8),
          _scheduleItem(
              "10.00 - 12.00", "Ilmu Pengetahuan Alam", "Bpk. Steve Jobs S.Kom"),
          const SizedBox(height: 8),
          const Center(
              child: Icon(Icons.keyboard_arrow_down, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _scheduleItem(String time, String subject, String teacher) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              time,
              style: const TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subject,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  teacher,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
