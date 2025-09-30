import 'package:flutter/material.dart';
import 'mulai_ujian_page.dart';

class UjianPage extends StatelessWidget {
  const UjianPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEFF6FF), // biru muda
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(80),
        child: Container(
          decoration: const BoxDecoration(color: Colors.white, boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 4,
              offset: Offset(0, 2),
            )
          ]),
          child: SafeArea(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.black),
                  onPressed: () => Navigator.pop(context),
                ),
                Image.asset("assets/logo-cerdig.png", height: 126),
                const SizedBox(width: 48), // supaya logo tetap center
              ],
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          _examCard(context, "Ujian Semester", "Matematika", "120 Menit",
              "2023-11-15", "12:45 - 17:32", "50 Pg - 10 Essay"),
          _examCard(context, "Ujian Semester", "Ilmu Pengetahuan Alam",
              "120 Menit", "2023-11-15", "12:45 - 17:32", "50 Pg - 10 Essay"),
          _examCard(context, "Ujian Semester", "Ilmu Pengetahuan Alam",
              "120 Menit", "2023-11-15", "12:45 - 17:32", "50 Pg - 10 Essay"),
          _examCard(context, "Ujian Semester", "Ilmu Pengetahuan Alam",
              "120 Menit", "2023-11-15", "12:45 - 17:32", "50 Pg - 10 Essay"),
          _examCard(context, "Ujian Semester", "Ilmu Pengetahuan Alam",
              "120 Menit", "2023-11-15", "12:45 - 17:32", "50 Pg - 10 Essay"),
        ],
      ),
    );
  }

  Widget _examCard(BuildContext context, String title, String subject,
      String duration, String date, String time, String detail) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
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
          // Baris judul & durasi
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 14)),
              Text(duration,
                  style: const TextStyle(
                      fontWeight: FontWeight.w500, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 6),

          // Mapel + tanggal/waktu
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(subject,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w500)),
              Text("$date\n$time",
                  textAlign: TextAlign.right,
                  style: const TextStyle(fontSize: 12, color: Colors.black54)),
            ],
          ),
          const SizedBox(height: 10),

          // Garis dengan titik di kiri kanan
          Row(
            children: const [
              CircleAvatar(radius: 5, backgroundColor: Colors.black),
              Expanded(
                child: Divider(
                  color: Colors.black54,
                  thickness: 1,
                  indent: 6,
                  endIndent: 6,
                ),
              ),
              CircleAvatar(radius: 5, backgroundColor: Colors.black),
            ],
          ),
          const SizedBox(height: 10),

          // Info soal + tombol mulai
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(detail,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w400)),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MulaiUjianPage(subject: subject),
                    ),
                  );
                },
                child: const Text("Mulai",
                    style: TextStyle(color: Colors.white)),
              ),
            ],
          )
        ],
      ),
    );
  }
}
