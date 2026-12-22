import 'package:flutter/services.dart';

class RibuanFormatter extends TextInputFormatter {
  // Ubah 5000000 menjadi "5.000.000"
  static String format(int angka) {
    final teks = angka.toString();
    final hasil = StringBuffer();
    for (int i = 0; i < teks.length; i++) {
      if (i > 0 && (teks.length - i) % 3 == 0) hasil.write('.');
      hasil.write(teks[i]);
    }
    return hasil.toString();
  }

  // Ubah "5.000.000" kembali menjadi 5000000
  static int? baca(String teks) {
    return int.tryParse(teks.replaceAll('.', '').trim());
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digit = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digit.isEmpty) return const TextEditingValue(text: '');
    if (digit.length > 12) return oldValue; // batas wajar
    final teks = format(int.parse(digit));
    return TextEditingValue(
      text: teks,
      selection: TextSelection.collapsed(offset: teks.length),
    );
  }
}