# DompetKu

Aplikasi Android pencatat keuangan pribadi, dibuat dengan Flutter, Dart, dan SQLite.

## Tampilan

<p align="center">
  <img src="screenshots/utama.jpg" width="250" alt="Halaman utama">
  <img src="screenshots/form.jpg" width="250" alt="Form tambah transaksi">
  <img src="screenshots/rekap.jpg" width="250" alt="Rekap bulanan">
</p>

## Unduh

Unduh APK terbaru di halaman [Releases](https://github.com/Diah7/Dompetku/releases).

## Fitur

- Tambah, lihat, ubah, dan hapus transaksi
- Total saldo otomatis dan ringkasan bulan berjalan
- Kategori dengan ikon dan warna sendiri
- Pencarian transaksi dan filter per bulan
- Rekap bulanan dengan grafik lingkaran pengeluaran per kategori
- Anggaran per kategori dengan bilah peringatan
- Ekspor CSV yang bisa dibuka di Excel
- Pemisah ribuan otomatis saat mengetik jumlah
- Mode terang dan gelap mengikuti pengaturan HP
- Data tersimpan permanen di perangkat (SQLite)

## Teknologi

- Flutter dan Dart
- SQLite (paket `sqflite`)
- Grafik (paket `fl_chart`)
- Ekspor dan berbagi file (paket `share_plus` dan `path_provider`)
- Tes otomatis (`flutter test`)

## Cara menjalankan

1. Pasang Flutter SDK dan Android Studio
2. Clone repositori ini
3. Jalankan `flutter pub get`
4. Hubungkan HP Android (USB debugging), lalu jalankan `flutter run`