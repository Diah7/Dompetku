import 'package:flutter/material.dart';

class Tema {
  static const utama = Color(0xFF0F766E); // hijau tosca tua
  static const krem = Color(0xFFFFF8EF); // latar hangat
  static const kuning = Color(0xFFFFC857);
  static const koral = Color(0xFFFF7A59);
  static const mint = Color(0xFF7ADFC4);
  static const koralMuda = Color(0xFFFFB4A0);

  // Ikon per kategori
  static IconData ikonKategori(String kategori) {
    switch (kategori) {
      case 'Makan':
        return Icons.restaurant;
      case 'Transportasi':
        return Icons.directions_bus;
      case 'Belanja':
        return Icons.shopping_bag;
      case 'Tagihan':
        return Icons.receipt_long;
      case 'Hiburan':
        return Icons.sports_esports;
      case 'Gaji':
        return Icons.payments;
      case 'Bonus':
        return Icons.card_giftcard;
      default:
        return Icons.category;
    }
  }

  // Warna per kategori (nuansa hangat, serasi dengan latar krem)
  static Color warnaKategori(String kategori) {
    switch (kategori) {
      case 'Makan':
        return const Color(0xFFFF7A59);
      case 'Transportasi':
        return const Color(0xFF3B82A0);
      case 'Belanja':
        return const Color(0xFFE0A100);
      case 'Tagihan':
        return const Color(0xFF8B6F9E);
      case 'Hiburan':
        return const Color(0xFFD9627B);
      case 'Gaji':
        return const Color(0xFF0F766E);
      case 'Bonus':
        return const Color(0xFF3FA796);
      default:
        return const Color(0xFF8A8F98);
    }
  }
}