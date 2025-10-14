import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart'; // ✅ inisialisasi locale
import 'domain_page.dart';
import 'login_page.dart';
import 'mainpage_murid.dart';
import 'absensi_page.dart';
import 'session_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ Tambahkan inisialisasi locale Indonesia
  await initializeDateFormatting('id_ID', null);

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  /// Halaman awal sementara
  Widget _startPage = const Scaffold(
    body: Center(child: CircularProgressIndicator()),
  );

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  /// ✅ Cek apakah user masih login
  Future<void> _checkSession() async {
    final session = await SessionService.getSession();

    if (mounted) {
      setState(() {
        if (session != null &&
            session['token'] != null &&
            session['schoolCode'] != null) {
          _startPage = MainPage(
            token: session['token']!,
            schoolCode: session['schoolCode']!,
          );
        } else {
          _startPage = const DomainPage();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CERdig App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.white,
      ),

      // ✅ Halaman awal dinamis
      home: _startPage,

      // ✅ Daftar route penting
      routes: {
        '/domain': (_) => const DomainPage(),
        '/login': (_) => const LoginPage(),
        '/absensi': (_) => const AbsensiPage(), // menu absensi langsung buka kamera
      },

      // ✅ Arahkan Login → MainPage dengan argumen token & kode sekolah
      onGenerateRoute: (settings) {
        if (settings.name == '/mainpage') {
          final args = settings.arguments as Map<String, dynamic>;
          return MaterialPageRoute(
            builder: (_) => MainPage(
              token: args['token'],
              schoolCode: args['schoolCode'],
            ),
          );
        }
        return null;
      },
    );
  }
}
