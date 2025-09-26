import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'absensi_page.dart';
import 'ujian_page.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  final Color primaryColor = const Color(0xFFFF3B30);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        title: Image.asset(
          "assets/logo-cerdig.png", // logo CERdig
          height: 120,
        ),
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
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ---------- Pengumuman ----------
            Container(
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text(
                        "Judul Pengumuman",
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Text("12-12-2024",
                          style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.red.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      "Pengumuman",
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.red),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text("Keterangan Singkat Pengumuman"),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ---------- Menu ----------
            GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _menuItemSvgBase("absensi", "Absensi", () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const AbsensiPage()),
                  );
                }),
                _menuItem(Icons.book, "Mapel Absen", () {}),
                _menuItem(Icons.calendar_month, "Jadwal", () {}),
                _menuItem(Icons.info, "Informasi", () {}),
                _menuItemSvgBase("ujian", "Ujian/Kuis", () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const UjianPage()),
                  );
                }),
                _menuItem(Icons.payment, "Iuran", () {}),
                _menuItem(Icons.menu_book, "E-Dokumen", () {}),
                _menuItem(Icons.note, "Catatan", () {}),
              ],
            ),
            const SizedBox(height: 20),

            // ---------- Jadwal ----------
            Container(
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
                  const Text(
                    "Selasa",
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  const Text(
                    "12 Desember 2024",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _scheduleItem("08.00 - 09.00", "Bahasa Mongolia",
                      "Bpk. Steve Jobs S.Kom"),
                  const Divider(),
                  _scheduleItem("10.00 - 12.00", "Ilmu Pengetahuan Alam",
                      "Bpk. Steve Jobs S.Kom"),
                  const SizedBox(height: 8),
                  const Center(
                      child: Icon(Icons.keyboard_arrow_down,
                          color: Colors.grey)),
                ],
              ),
            ),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: primaryColor,
        shape: const CircleBorder(),
        child: const Icon(Icons.camera_alt, size: 28, color: Colors.white),
        onPressed: () {
          _onItemTapped(2);
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: _selectedIndex,
          selectedItemColor: Colors.red,
          unselectedItemColor: Colors.grey,
          onTap: _onItemTapped,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
            BottomNavigationBarItem(
                icon: Icon(Icons.menu_book), label: "E-Materi"),
            BottomNavigationBarItem(
                icon: Icon(Icons.camera_alt), label: "Absen"),
            BottomNavigationBarItem(
                icon: Icon(Icons.assignment), label: "Tugas"),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profil"),
          ],
        ),
      ),
    );
  }

  /// Menu item default Material
  Widget _menuItem(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.red,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: Colors.white),
          ),
          const SizedBox(height: 6),
          Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  /// Menu item dengan SVG (bg + icon)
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
              SvgPicture.asset(bgAsset, width: 56, height: 56),
              SvgPicture.asset(iconAsset, width: 28, height: 28),
            ],
          ),
          const SizedBox(height: 6),
          Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  /// Helper biar cukup panggil nama dasar ("absensi", "ujian", dst)
  Widget _menuItemSvgBase(
      String baseName, String label, VoidCallback onTap) {
    return _menuItemSvg(
      label,
      "assets2/bg_$baseName.svg",
      "assets2/dalem_$baseName.svg",
      onTap,
    );
  }

  Widget _scheduleItem(String time, String subject, String teacher) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 90,
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: Colors.red.shade100,
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          child: Text(time,
              style: const TextStyle(
                  color: Colors.red, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(subject,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 14)),
              Text(teacher, style: const TextStyle(fontSize: 12)),
            ],
          ),
        )
      ],
    );
  }
}
