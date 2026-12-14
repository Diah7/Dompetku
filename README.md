# DompetKu

Aplikasi Android pencatat keuangan pribadi, dibuat dengan Flutter, Dart, dan SQLite.

## Fitur

**Versi 1 (selesai)**
- Tambah, lihat, ubah, dan hapus transaksi
- Total saldo otomatis (pemasukan dikurangi pengeluaran)
- Data tersimpan permanen di perangkat (SQLite)

**Versi 2 (selesai)**
- Kategori untuk setiap transaksi
- Rekap bulanan: pemasukan, pengeluaran, selisih, dan pengeluaran per kategori

**Versi 3 (selesai)**
- Grafik lingkaran pengeluaran per kategori

**Rencana**
- Versi 4: ekspor CSV/Excel

## Teknologi

- Flutter dan Dart
- SQLite (paket `sqflite`)
- Grafik (paket `fl_chart`)

## Cara menjalankan

1. Pasang Flutter SDK dan Android Studio
2. Clone repositori ini
3. Jalankan `flutter pub get`
4. Hubungkan HP Android (USB debugging), lalu jalankan `flutter run`