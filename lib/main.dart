import 'package:flutter/material.dart';
import 'screens/daftar_transaksi.dart';
import 'tema.dart';

void main() {
  runApp(const DompetKuApp());
}

class DompetKuApp extends StatelessWidget {
  const DompetKuApp({super.key});

  ThemeData _buatTema(Brightness kecerahan) {
    final gelap = kecerahan == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Tema.utama,
        brightness: kecerahan,
      ),
      scaffoldBackgroundColor: gelap ? const Color(0xFF14181B) : Tema.krem,
      appBarTheme: AppBarTheme(
        backgroundColor: gelap ? const Color(0xFF14181B) : Tema.krem,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: gelap ? Colors.white : const Color(0xFF1F2937),
          fontSize: 22,
          fontWeight: FontWeight.w800,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: Tema.koral,
        foregroundColor: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DompetKu',
      debugShowCheckedModeBanner: false,
      theme: _buatTema(Brightness.light),
      darkTheme: _buatTema(Brightness.dark),
      themeMode: ThemeMode.system,
      home: const DaftarTransaksiScreen(),
    );
  }
}