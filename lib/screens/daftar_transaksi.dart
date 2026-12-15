import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/transaksi.dart';
import '../services/ekspor_csv.dart';
import '../tema.dart';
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
    });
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('DompetKu'),
        actions: [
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
          Expanded(
            child: _daftar.isEmpty
                ? const Center(child: Text('Belum ada transaksi'))
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 90),
                    itemCount: _daftar.length,
                    itemBuilder: (context, index) {
                      final t = _daftar[index];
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