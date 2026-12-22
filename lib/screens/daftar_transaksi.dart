import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/transaksi.dart';
import '../services/ekspor_csv.dart';
import '../tema.dart';
import 'anggaran.dart';
import 'form_transaksi.dart';
import 'rekap_bulanan.dart';

class DaftarTransaksiScreen extends StatefulWidget {
  const DaftarTransaksiScreen({super.key});

  @override
  State<DaftarTransaksiScreen> createState() => _DaftarTransaksiScreenState();
}

class _DaftarTransaksiScreenState extends State<DaftarTransaksiScreen> {
  List<Transaksi> _daftar = [];
  int _saldo = 0;
  int _masuk = 0;
  int _keluar = 0;
  String _kata = '';
  String? _bulanDipilih; // format 'tahun-bulan', null = semua bulan

  static const _namaBulan = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  @override
  void initState() {
    super.initState();
    _muatData();
  }

  Future<void> _muatData() async {
    final sekarang = DateTime.now();
    final data = await DbHelper.instance.semua();
    final saldo = await DbHelper.instance.saldo();
    final rekap =
        await DbHelper.instance.rekapBulan(sekarang.year, sekarang.month);
    if (!mounted) return;
    setState(() {
      _daftar = data;
      _saldo = saldo;
      _masuk = rekap['masuk'] ?? 0;
      _keluar = rekap['keluar'] ?? 0;
      if (_bulanDipilih != null && !_daftarBulan.contains(_bulanDipilih)) {
        _bulanDipilih = null;
      }
    });
  }

  String _kunciBulan(DateTime t) => '${t.year}-${t.month}';

  String _labelBulan(String kunci) {
    final bagian = kunci.split('-');
    return '${_namaBulan[int.parse(bagian[1]) - 1]} ${bagian[0]}';
  }

  List<String> get _daftarBulan {
    final hasil = <String>{};
    for (final t in _daftar) {
      hasil.add(_kunciBulan(t.tanggal));
    }
    return hasil.toList();
  }

  List<Transaksi> get _tersaring {
    final kata = _kata.trim().toLowerCase();
    return _daftar.where((t) {
      if (_bulanDipilih != null && _kunciBulan(t.tanggal) != _bulanDipilih) {
        return false;
      }
      if (kata.isEmpty) return true;
      return t.keterangan.toLowerCase().contains(kata) ||
          t.kategori.toLowerCase().contains(kata);
    }).toList();
  }

  Future<void> _bukaForm([Transaksi? t]) async {
    final berhasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => FormTransaksiScreen(transaksi: t)),
    );
    if (berhasil == true) _muatData();
  }

  Future<void> _hapus(Transaksi t) async {
    await DbHelper.instance.hapus(t.id!);
    _muatData();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('"${t.keterangan}" dihapus')));
  }

  Future<bool> _konfirmasiHapus(Transaksi t) async {
    final hasil = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus transaksi?'),
        content: Text('"${t.keterangan}" akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    return hasil == true;
  }

  String _rupiah(int angka) {
    final teks = angka.abs().toString();
    final hasil = StringBuffer();
    for (int i = 0; i < teks.length; i++) {
      if (i > 0 && (teks.length - i) % 3 == 0) hasil.write('.');
      hasil.write(teks[i]);
    }
    return '${angka < 0 ? '-' : ''}Rp $hasil';
  }

  String _tanggal(DateTime t) => '${t.day}/${t.month}/${t.year}';

  Widget _lingkaran(double ukuran, Color warna) {
    return Container(
      width: ukuran,
      height: ukuran,
      decoration: BoxDecoration(color: warna, shape: BoxShape.circle),
    );
  }

  Widget _kotakRingkasan(String label, int nilai, Color warnaNilai) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0x26FFFFFF),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
            const SizedBox(height: 4),
            Text(
              _rupiah(nilai),
              style: TextStyle(
                color: warnaNilai,
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kartuSaldo() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Tema.utama,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -30,
            top: -30,
            child: _lingkaran(130, const Color(0x33FFC857)),
          ),
          Positioned(
            right: 50,
            bottom: -45,
            child: _lingkaran(90, const Color(0x1FFFFFFF)),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total saldo',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 6),
                Text(
                  _rupiah(_saldo),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    _kotakRingkasan('Masuk bulan ini', _masuk, Tema.mint),
                    const SizedBox(width: 10),
                    _kotakRingkasan(
                        'Keluar bulan ini', _keluar, Tema.koralMuda),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _barisFilter(int jumlahTampil) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: Column(
        children: [
          TextField(
            onChanged: (v) => setState(() => _kata = v),
            decoration: InputDecoration(
              hintText: 'Cari keterangan atau kategori',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Theme.of(context).colorScheme.surface,
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          Row(
            children: [
              Text(
                '$jumlahTampil transaksi',
                style: const TextStyle(color: Colors.grey),
              ),
              const Spacer(),
              DropdownButton<String?>(
                value: _bulanDipilih,
                underline: const SizedBox.shrink(),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('Semua bulan'),
                  ),
                  for (final b in _daftarBulan)
                    DropdownMenuItem<String?>(
                      value: b,
                      child: Text(_labelBulan(b)),
                    ),
                ],
                onChanged: (v) => setState(() => _bulanDipilih = v),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tampil = _tersaring;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: const Text('DompetKu'),
        actions: [
          IconButton(
            icon: const Icon(Icons.track_changes),
            tooltip: 'Anggaran',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AnggaranScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.file_download_outlined),
            tooltip: 'Ekspor CSV',
            onPressed: () => EksporCsv.bagikan(),
          ),
          IconButton(
            icon: const Icon(Icons.bar_chart_rounded),
            tooltip: 'Rekap bulanan',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RekapBulananScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          _kartuSaldo(),
          _barisFilter(tampil.length),
          Expanded(
            child: tampil.isEmpty
                ? Center(
                    child: Text(
                      _daftar.isEmpty
                          ? 'Belum ada transaksi'
                          : 'Tidak ada transaksi yang cocok',
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 90),
                    itemCount: tampil.length,
                    itemBuilder: (context, index) {
                      final t = tampil[index];
                      final masuk = t.jenis == 'pemasukan';
                      return Dismissible(
                        key: ValueKey(t.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          color: Tema.koral,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        confirmDismiss: (_) => _konfirmasiHapus(t),
                        onDismissed: (_) => _hapus(t),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor:
                                Tema.warnaKategori(t.kategori).withAlpha(40),
                            child: Icon(
                              Tema.ikonKategori(t.kategori),
                              color: Tema.warnaKategori(t.kategori),
                              size: 22,
                            ),
                          ),
                          title: Text(t.keterangan),
                          subtitle:
                              Text('${t.kategori} • ${_tanggal(t.tanggal)}'),
                          trailing: Text(
                            '${masuk ? '+' : '-'}${_rupiah(t.jumlah)}',
                            style: TextStyle(
                              color: masuk ? Tema.utama : Tema.koral,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          onTap: () => _bukaForm(t),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _bukaForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}