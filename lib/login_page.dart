import 'package:flutter/material.dart';
import 'mainpage_murid.dart';
import 'auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'session_service.dart'; // ✅ Tambahan untuk session

class LoginPage extends StatefulWidget {
  final Map<String, dynamic>? schoolData;

  const LoginPage({super.key, this.schoolData});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool isLoading = false;
  bool rememberMe = false;
  bool obscurePassword = true;

  Future<void> _login() async {
    if (usernameController.text.isEmpty || passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Username & password wajib diisi")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      // ✅ Ambil schoolCode dari widget atau SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      String schoolCode = widget.schoolData?["code"]?.toString() ?? "";
      if (schoolCode.isEmpty) {
        schoolCode = prefs.getString("school_code") ?? "";
      }

      if (schoolCode.isEmpty) {
        throw Exception("Kode sekolah tidak ditemukan. Silakan masukkan kode sekolah dulu.");
      }

      // ✅ Cetak untuk debug
      debugPrint("🟢 SchoolCode digunakan untuk login: $schoolCode");

      final response = await AuthService.login(
        username: usernameController.text,
        password: passwordController.text,
        schoolCode: schoolCode,
      );

      if (response != null) {
        // ============================
        // Ambil token dari berbagai kemungkinan key
        // ============================
        String? token;
        if (response is Map && response.containsKey('token')) {
          token = response['token']?.toString();
        } else if (response is Map && response.containsKey('access_token')) {
          token = response['access_token']?.toString();
        } else if (response is Map &&
            response.containsKey('data') &&
            response['data'] is Map) {
          final data = response['data'] as Map;
          token = (data['token'] ??
                  data['access_token'] ??
                  data['accessToken'])
              ?.toString();
        }

        // ✅ Simpan ke SharedPreferences
        if (token != null) await prefs.setString('token', token);
        await prefs.setString('school_code', schoolCode); // Pastikan disimpan kembali

        // ✅ Tambahan baru — simpan session otomatis
        if (token != null && schoolCode.isNotEmpty) {
          await SessionService.saveSession(token, schoolCode);
        }

        // ✅ Arahkan ke MainPage + kirim arguments
        Navigator.pushReplacementNamed(
          context,
          '/mainpage',
          arguments: {
            "token": token ?? "",
            "schoolCode": schoolCode,
          },
        );
        return;
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Login gagal: $e")),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final logoUrl = widget.schoolData?["logo"];
    final schoolName = widget.schoolData?["name"] ?? "Sekolah Cerdig Premium";

    return Scaffold(
      body: Stack(
        children: [
          // Tombol "Ganti Kode Sekolah"
          Positioned(
            top: 40,
            right: 20,
            child: TextButton.icon(
              onPressed: () {
                Navigator.pushReplacementNamed(context, '/domain');
              },
              icon: const Icon(Icons.sync, color: Colors.red),
              label: const Text(
                "Ganti Kode Sekolah",
                style: TextStyle(color: Colors.red),
              ),
            ),
          ),

          // Form Login
          Center(
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 6,
              margin: const EdgeInsets.symmetric(horizontal: 30),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Logo sekolah
                    if (logoUrl != null && logoUrl.isNotEmpty)
                      Image.network(
                        logoUrl,
                        height: 100,
                        errorBuilder: (context, error, stackTrace) {
                          return Image.asset(
                            'assets/logo-cerdig.png',
                            height: 100,
                          );
                        },
                      )
                    else
                      Image.asset(
                        'assets/logo-cerdig.png',
                        height: 100,
                      ),
                    const SizedBox(height: 20),

                    const Text(
                      "Selamat Datang",
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                    const SizedBox(height: 4),

                    Text(
                      schoolName,
                      style: const TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 20),

                    // Username
                    TextField(
                      controller: usernameController,
                      decoration: const InputDecoration(
                        hintText: "Username",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Password
                    TextField(
                      controller: passwordController,
                      obscureText: obscurePassword,
                      decoration: InputDecoration(
                        hintText: "Password",
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          icon: Icon(
                            obscurePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () {
                            setState(() {
                              obscurePassword = !obscurePassword;
                            });
                          },
                        ),
                      ),
                    ),

                    // Remember Me
                    Row(
                      children: [
                        Checkbox(
                          value: rememberMe,
                          onChanged: (value) {
                            setState(() {
                              rememberMe = value ?? false;
                            });
                          },
                        ),
                        const Text("Ingat Saya")
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Tombol Login
                    isLoading
                        ? const CircularProgressIndicator()
                        : SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              onPressed: _login,
                              icon:
                                  const Icon(Icons.login, color: Colors.white),
                              label: const Text(
                                "Masuk",
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                          ),
                    const SizedBox(height: 10),
                    const Text(
                      "2020© Cerdig v4.0.0",
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    )
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
