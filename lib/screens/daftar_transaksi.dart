import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/transaksi.dart';
import '../services/ekspor_csv.dart';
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

  @override
  void initState() {
    super.initState();
    _muatData();
  }

  Future<void> _muatData() async {
    final data = await DbHelper.instance.semua();
    final saldo = await DbHelper.instance.saldo();
    if (!mounted) return;
    setState(() {
      _daftar = data;
      _saldo = saldo;
    });
  }

  // Buka form: kosong (tambah) atau terisi (ubah)
  Future<void> _bukaForm([Transaksi? t]) async {
    final berhasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => FormTransaksiScreen(transaksi: t)),
    );
    if (berhasil == true) _muatData();
  }

  // Hapus transaksi, lalu muat ulang data
  Future<void> _hapus(Transaksi t) async {
    await DbHelper.instance.hapus(t.id!);
    _muatData();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('"${t.keterangan}" dihapus')));
  }

  // Tanya dulu sebelum menghapus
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('DompetKu'),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download),
            tooltip: 'Ekspor CSV',
            onPressed: () => EksporCsv.bagikan(),
          ),
          IconButton(
            icon: const Icon(Icons.bar_chart),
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
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Total Saldo'),
                const SizedBox(height: 8),
                Text(
                  _rupiah(_saldo),
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _daftar.isEmpty
                ? const Center(child: Text('Belum ada transaksi'))
                : ListView.builder(
                    itemCount: _daftar.length,
                    itemBuilder: (context, index) {
                      final t = _daftar[index];
                      final masuk = t.jenis == 'pemasukan';
                      return Dismissible(
                        key: ValueKey(t.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        confirmDismiss: (_) => _konfirmasiHapus(t),
                        onDismissed: (_) => _hapus(t),
                        child: ListTile(
                          leading: Icon(
                            masuk ? Icons.arrow_downward : Icons.arrow_upward,
                            color: masuk ? Colors.green : Colors.red,
                          ),
                          title: Text(t.keterangan),
                          subtitle:
                              Text('${t.kategori} • ${_tanggal(t.tanggal)}'),
                          trailing: Text(
                            '${masuk ? '+' : '-'}${_rupiah(t.jumlah)}',
                            style: TextStyle(
                              color: masuk ? Colors.green : Colors.red,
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