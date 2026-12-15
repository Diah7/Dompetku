import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../database/db_helper.dart';

class EksporCsv {
  // Bungkus teks dengan tanda kutip, supaya tanda ; atau koma di dalamnya aman.
  // Teks yang diawali = + - @ diberi tanda ' agar tidak dibaca Excel sebagai rumus.
  static String _sel(String teks) {
    var bersih = teks.replaceAll('"', '""');
    if (bersih.startsWith('=') ||
        bersih.startsWith('+') ||
        bersih.startsWith('-') ||
        bersih.startsWith('@')) {
      bersih = "'$bersih";
    }
    return '"$bersih"';
  }

  static String _tanggal(DateTime t) =>
      '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';

  static Future<void> bagikan() async {
    final data = await DbHelper.instance.semua();

    // \uFEFF membuat Excel membaca huruf dengan benar
    final isi = StringBuffer('\uFEFF');
    // Pemisah titik koma (;) supaya Excel berbahasa Indonesia langsung membagi kolom
    isi.writeln('Tanggal;Jenis;Kategori;Keterangan;Jumlah');
    for (final t in data) {
      isi.writeln(
        [
          _tanggal(t.tanggal),
          t.jenis,
          t.kategori,
          _sel(t.keterangan),
          t.jumlah,
        ].join(';'),
      );
    }

    final folder = await getTemporaryDirectory();
    final file = File('${folder.path}/dompetku_transaksi.csv');
    await file.writeAsString(isi.toString());

    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path)], text: 'Data transaksi DompetKu'),
    );
  }
}
