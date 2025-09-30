import 'package:flutter/material.dart';
import 'domain_page.dart';
import 'login_page.dart';
import 'mainpage_murid.dart';
import 'absensi_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Aplikasi Sekolah',
      theme: ThemeData(primarySwatch: Colors.blue),

      // Halaman awal
      initialRoute: '/domain',

      // Route generator
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/domain':
            return MaterialPageRoute(builder: (_) => const DomainPage());

          case '/login':
            final args = settings.arguments != null
                ? settings.arguments as Map<String, dynamic>
                : null;
            return MaterialPageRoute(
              builder: (_) => LoginPage(schoolData: args),
            );

          case '/mainpage':
            final args = settings.arguments as Map<String, dynamic>;
            return MaterialPageRoute(
              builder: (_) => MainPage(
                token: args['token'],
                schoolCode: args['schoolCode'],
              ),
            );

          case '/absensi':
            return MaterialPageRoute(builder: (_) => const AbsensiPage());
        }
        return null;
      },
    );
  }
}
