import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

// Import semua halaman
import 'domain_page.dart';
import 'login_page.dart';
import 'mainpage_murid.dart';
import 'absensi_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi locale (biar DateFormat ga error)
  await initializeDateFormatting('id_ID', null);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CERdig',
      theme: ThemeData(primarySwatch: Colors.red),

      // Halaman awal
      initialRoute: '/domain',

      // Daftar route
      routes: {
        '/domain': (context) => const DomainPage(), // Stateless
        '/login': (context) => const LoginPage(),   // Stateless
        '/mainpage': (context) => MainPage(),       // Stateful → tanpa const
        '/absensi': (context) => AbsensiPage(),     // Stateful → tanpa const
      },
    );
  }
}
