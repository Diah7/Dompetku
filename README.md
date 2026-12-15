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

**Versi 1 (selesai)**
- Tambah, lihat, ubah, dan hapus transaksi
- Total saldo otomatis (pemasukan dikurangi pengeluaran)
- Data tersimpan permanen di perangkat (SQLite)

**Versi 2 (selesai)**
- Kategori untuk setiap transaksi
- Rekap bulanan: pemasukan, pengeluaran, selisih, dan pengeluaran per kategori

**Versi 3 (selesai)**
- Grafik lingkaran pengeluaran per kategori

**Versi 4 (selesai)**
- Ekspor transaksi ke CSV yang bisa dibuka di Excel dan dibagikan lewat WhatsApp, email, atau Drive

## Teknologi

- Flutter dan Dart
- SQLite (paket `sqflite`)
- Grafik (paket `fl_chart`)
- Ekspor dan berbagi file (paket `share_plus` dan `path_provider`)

## Cara menjalankan

1. Pasang Flutter SDK dan Android Studio
2. Clone repositori ini
3. Jalankan `flutter pub get`
4. Hubungkan HP Android (USB debugging), lalu jalankan `flutter run`