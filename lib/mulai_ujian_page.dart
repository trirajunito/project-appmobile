import 'package:flutter/material.dart';

class MulaiUjianPage extends StatefulWidget {
  final String subject;

  const MulaiUjianPage({super.key, required this.subject});

  @override
  State<MulaiUjianPage> createState() => _MulaiUjianPageState();
}

class _MulaiUjianPageState extends State<MulaiUjianPage> {
  int currentQuestion = 0;
  late List<int?> answers;

  final List<Map<String, dynamic>> questions = List.generate(15, (index) {
    return {
      "question": "Ini adalah soal nomor ${index + 1}. "
          "Tuliskan jawaban yang benar untuk soal ini.",
      "options": [
        "Pilihan A untuk soal ${index + 1}",
        "Pilihan B untuk soal ${index + 1}",
        "Pilihan C untuk soal ${index + 1}",
        "Pilihan D untuk soal ${index + 1}",
      ]
    };
  });

  @override
  void initState() {
    super.initState();
    answers = List<int?>.filled(questions.length, null);
  }

  void selectAnswer(int index) {
    setState(() {
      answers[currentQuestion] = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final soal = questions[currentQuestion];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 2,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Image.asset("assets/logo-cerdig.png", height: 90),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.menu, color: Colors.black),
            onPressed: () {
              showDialog(
                context: context,
                builder: (_) {
                  return Dialog(
                    insetPadding:
                        const EdgeInsets.only(top: 80, right: 20, left: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 🔹 Header
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Nomor Soal",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              IconButton(
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                icon: const Icon(Icons.close, size: 18),
                                onPressed: () => Navigator.pop(context),
                              )
                            ],
                          ),
                          const SizedBox(height: 8),

                          // 🔹 Grid nomor soal (kecil, rapih di atas)
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 5, // 5 kolom sesuai desain
                              mainAxisSpacing: 8,
                              crossAxisSpacing: 8,
                              childAspectRatio: 1.2,
                            ),
                            itemCount: questions.length,
                            itemBuilder: (context, index) {
                              final isActive = index == currentQuestion;
                              final isAnswered = answers[index] != null;

                              return GestureDetector(
                                onTap: () {
                                  setState(() => currentQuestion = index);
                                  Navigator.pop(context);
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: isActive
                                        ? Colors.teal
                                        : (isAnswered
                                            ? Colors.green.shade200
                                            : Colors.teal.shade100),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    "${index + 1}",
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: isActive
                                          ? Colors.white
                                          : Colors.black,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          )
        ],
      ),
      body: Column(
        children: [
          // 🔹 Kotak "Soal Aktif"
          Container(
            width: double.infinity,
            color: Colors.grey.shade200,
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const Text(
                  "Soal Aktif:",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  radius: 14,
                  backgroundColor: Colors.teal,
                  child: Text(
                    "${currentQuestion + 1}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 🔹 Area Soal
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Soal Nomor ${currentQuestion + 1}",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      soal["question"],
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 16),

                    // 🔹 Pilihan jawaban
                    ...List.generate(soal["options"].length, (i) {
                      final isSelected = answers[currentQuestion] == i;
                      return GestureDetector(
                        onTap: () => selectAnswer(i),
                        child: Card(
                          color: isSelected
                              ? Colors.teal.shade100
                              : Colors.grey.shade100,
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  String.fromCharCode(65 + i),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    soal["options"][i],
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),

          // 🔹 Tombol navigasi
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.lightGreenAccent,
                  ),
                  onPressed: currentQuestion > 0
                      ? () => setState(() => currentQuestion--)
                      : null,
                  child: const Text("Sebelumnya"),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.yellowAccent,
                  ),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Ditandai ragu-ragu")),
                    );
                  },
                  child: const Text("Ragu - Ragu"),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.lightGreenAccent,
                  ),
                  onPressed: () {
                    if (currentQuestion < questions.length - 1) {
                      setState(() => currentQuestion++);
                    } else {
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text("Selesai"),
                          content: const Text(
                            "Kamu sudah menjawab semua soal.",
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text("OK"),
                            ),
                          ],
                        ),
                      );
                    }
                  },
                  child: Text(
                    currentQuestion < questions.length - 1
                        ? "Selanjutnya"
                        : "Selesai",
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
