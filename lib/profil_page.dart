import 'package:flutter/material.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F7FF),

      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                ),

                // FOTO PROFIL
                const CircleAvatar(
                  radius: 55,
                  backgroundImage: NetworkImage(
                    "https://i.postimg.cc/tCzHdV1g/profile.jpg",
                  ),
                ),
                const SizedBox(height: 12),

                // NAMA
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  decoration: BoxDecoration(
                    color: Colors.redAccent,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 6,
                        offset: Offset(0, 3),
                      )
                    ],
                  ),
                  child: const Center(
                    child: Text(
                      "Muhammad Rafi'i Hidayat",
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                _menuGrid(),
              ],
            ),
          ),
        ),
      ),

      bottomNavigationBar: _bottomNav(context),
    );
  }

  // GRID MENU
  Widget _menuGrid() {
    return GridView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 15,
        crossAxisSpacing: 15,
        childAspectRatio: 1.2,
      ),
      children: [
        _menuCard(Icons.person, "Informasi User", Colors.greenAccent),
        _menuCard(Icons.school, "Profile Sekolah", Colors.lightBlueAccent),
        _menuCard(Icons.key, "Informasi User", Colors.yellowAccent),
        _menuCard(Icons.note, "Catatan", Colors.purpleAccent),
        _menuCard(Icons.file_copy, "E-Document", Colors.orangeAccent),
        _menuCard(Icons.logout, "Logout", Colors.redAccent),
      ],
    );
  }

  // KARTU MENU
  Widget _menuCard(IconData icon, String title, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 5,
            offset: Offset(0, 3),
          )
        ],
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: Colors.white),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            )
          ],
        ),
      ),
    );
  }

  // BOTTOM NAV DENGAN NAVIGASI LENGKAP
  Widget _bottomNav(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: 4, // posisi profil
      type: BottomNavigationBarType.fixed,
      onTap: (index) {
        if (index == 0) {
          Navigator.pushNamed(context, '/home');
        } else if (index == 1) {
          Navigator.pushNamed(context, '/materi');
        } else if (index == 2) {
          Navigator.pushNamed(context, '/absen');
        } else if (index == 3) {
          Navigator.pushNamed(context, '/tugas');
        } else if (index == 4) {
          // sudah di profil → tidak aksi
        }
      },
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
        BottomNavigationBarItem(icon: Icon(Icons.book), label: "E-Materi"),
        BottomNavigationBarItem(icon: Icon(Icons.camera_alt), label: "Absen"),
        BottomNavigationBarItem(icon: Icon(Icons.task), label: "Tugas"),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profil"),
      ],
    );
  }
}
