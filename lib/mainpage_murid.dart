  import 'package:flutter/material.dart';
  import 'package:flutter_svg/flutter_svg.dart';
  import 'absensi_page.dart';
  import 'ujian_page.dart';
  import 'auth_service.dart';
  import 'session_service.dart';
  import 'login_page.dart';
  import 'absensi2_page.dart';
  import 'profil_page.dart';
  import 'dart:ui';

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

    Widget inactiveIfNotAbsensi({
      required bool isAbsensi,
      required Widget child,
    }) {
      if (isAbsensi) return child;

      return Stack(
        children: [
          // konten asli (posisi TETAP)
          child,

          // overlay blur / pudar (NIMPA, bukan dorong)
          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.55), // atur terang di sini
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      );
    }

    Future<void> _loadUser() async {
      try {
        final session = await SessionService.getSession();
        String? localName = session?["userName"];

        if (localName == null || localName.isEmpty) {
          final data = await AuthService.me();
          localName = data?["data"]?["name"] ??
              data?["data"]?["username"] ??
              data?["user"]?["name"];
        }

        if (localName != null && localName.isNotEmpty) {
          await SessionService.saveUserName(localName);
        }

        setState(() {
          userName = localName ?? "User";
          isLoadingUser = false;
        });
      } catch (e) {
        setState(() {
          userName = "User";
          isLoadingUser = false;
        });
      }
    }

    // ------------------- LOGOUT -------------------
    Future<void> _logout() async {
      await SessionService.clearSession();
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

      if (index == 2) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const Absensi2Page()),
        );
      }
    }

    // ------------------- UI -------------------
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
                if (confirm == true) _logout();
              },
            ),
          ],
        ),

        // ------------------- BODY -------------------
        body: Stack(
          children: [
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
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center, // ✅ FIX
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Align(
                    alignment: Alignment.centerLeft, // teks tetap kiri
                    child: Text(
                      isLoadingUser ? "Memuat data..." : "Hai, $userName 👋",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _announcementCard(),
                const SizedBox(height: 20),
                _menuGrid(), // 🔥 SEKARANG BENERAN TENGAH
                const SizedBox(height: 20),
                _scheduleCard(),
              ],
            ),
          ),
          ],
        ),

        floatingActionButton: FloatingActionButton(
    backgroundColor: primaryColor,
    shape: const CircleBorder(),
    child: const Icon(Icons.camera_alt, size: 28, color: Colors.white),
    onPressed: () {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const Absensi2Page()),
      );
    },
  ),
            floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
            bottomNavigationBar: BottomAppBar(
            shape: const CircularNotchedRectangle(),
            notchMargin: 6,
            elevation: 8,
            color: const Color(0xFFF5F7FA),
            child: SizedBox(
              height: 56,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  SizedBox(width: 48), // kiri
                  SizedBox(width: 48), // kanan
                ],
              ),
            ),
          ),
      );
    }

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
                color: const Color(0xFFFF3B30),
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
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: SvgPicture.asset(
                "assets2/bg_menu.svg",
                fit: BoxFit.fill,
              ),
            ),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 420,
                ),
                child: GridView.count(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 12,
                  ),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  crossAxisCount: 4,
                  childAspectRatio: 0.9,
                  children: [
                    _menuItemSvg("Absensi", "assets2/bg_absensi.svg",
                        "assets2/dalem_absensi.svg", () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AbsensiPage()),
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
                        MaterialPageRoute(builder: (_) => const UjianPage()),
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
            ),
          ],
        ),
      );
    }
        // ------------------- MENU ITEM + BLUR -------------------
        Widget _menuItemSvg(
            String label, String bgAsset, String iconAsset, VoidCallback onTap) {
          bool isAbsensi = label == "Absensi";

          Widget content = Column(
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
          );

        return InkWell(
      onTap: isAbsensi ? onTap : null,
      child: inactiveIfNotAbsensi(
        isAbsensi: isAbsensi,
        child: SizedBox(
          height: 110, // 🔥 KUNCI UTAMA — TANPA INI TIDAK AKAN RAPIH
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
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    }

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
