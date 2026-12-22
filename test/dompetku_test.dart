import 'package:flutter_test/flutter_test.dart';
import 'package:dompetku/models/transaksi.dart';
import 'package:dompetku/services/input_ribuan.dart';

void main() {
  group('RibuanFormatter', () {
    test('memberi titik pemisah ribuan', () {
      expect(RibuanFormatter.format(0), '0');
      expect(RibuanFormatter.format(999), '999');
      expect(RibuanFormatter.format(1000), '1.000');
      expect(RibuanFormatter.format(5000000), '5.000.000');
    });

    test('membaca teks berformat kembali menjadi angka', () {
      expect(RibuanFormatter.baca('5.000.000'), 5000000);
      expect(RibuanFormatter.baca('25.000'), 25000);
      expect(RibuanFormatter.baca(''), isNull);
    });
  });

  group('Transaksi', () {
    test('toMap lalu fromMap menghasilkan data yang sama', () {
      final asli = Transaksi(
        id: 1,
        tanggal: DateTime(2026, 12, 15),
        jenis: 'pengeluaran',
        kategori: 'Makan',
        keterangan: 'makan siang',
        jumlah: 25000,
      );
      final salinan = Transaksi.fromMap(asli.toMap());

      expect(salinan.id, 1);
      expect(salinan.tanggal, DateTime(2026, 12, 15));
      expect(salinan.jenis, 'pengeluaran');
      expect(salinan.kategori, 'Makan');
      expect(salinan.keterangan, 'makan siang');
      expect(salinan.jumlah, 25000);
    });

    test('data lama tanpa kategori memakai Lainnya', () {
      final t = Transaksi.fromMap({
        'id': 2,
        'tanggal': '2026-12-01T00:00:00.000',
        'jenis': 'pemasukan',
        'keterangan': 'gaji',
        'jumlah': 5000000,
      });
      expect(t.kategori, 'Lainnya');
    });
  });
}