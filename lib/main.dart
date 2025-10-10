import 'package:flutter/material.dart';
import 'domain_page.dart';
import 'login_page.dart';
import 'mainpage_murid.dart';
import 'absensi_page.dart';
import 'session_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  /// Halaman awal (sementara loading)
  Widget _startPage = const Scaffold(
    body: Center(child: CircularProgressIndicator()),
  );

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  /// ✅ Cek apakah ada session aktif
  Future<void> _checkSession() async {
    final session = await SessionService.getSession();

    if (mounted) {
      setState(() {
        if (session != null) {
          // kalau masih ada token valid → langsung ke MainPage
          _startPage = MainPage(
            token: session['token']!,
            schoolCode: session['schoolCode']!,
          );
        } else {
          // kalau belum login → ke DomainPage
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

      // Halaman awal dinamis (DomainPage atau MainPage)
      home: _startPage,

      // Semua route penting
      routes: {
        '/domain': (_) => const DomainPage(),
        '/login': (_) => const LoginPage(),
        '/absensi': (_) => const AbsensiPage(),
      },

      /// ✅ Tambahkan ini supaya LoginPage bisa navigate ke MainPage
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
