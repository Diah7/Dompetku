import 'package:flutter/material.dart';
import '../database/db_helper.dart';

class RekapBulananScreen extends StatefulWidget {
  const RekapBulananScreen({super.key});

  @override
  State<RekapBulananScreen> createState() => _RekapBulananScreenState();
}

class _RekapBulananScreenState extends State<RekapBulananScreen> {
  late DateTime _bulan;
  int _masuk = 0;
  int _keluar = 0;
  List<Map<String, Object?>> _perKategori = [];

  static const _namaBulan = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  @override
  void initState() {
    super.initState();
    final sekarang = DateTime.now();
    _bulan = DateTime(sekarang.year, sekarang.month, 1);
    _muatData();
  }

  Future<void> _muatData() async {
    final rekap = await DbHelper.instance.rekapBulan(_bulan.year, _bulan.month);
    final kategori =
        await DbHelper.instance.pengeluaranPerKategori(_bulan.year, _bulan.month);
    if (!mounted) return;
    setState(() {
      _masuk = rekap['masuk'] ?? 0;
      _keluar = rekap['keluar'] ?? 0;
      _perKategori = kategori;
    });
  }

  void _geserBulan(int selisih) {
    setState(() {
      _bulan = DateTime(_bulan.year, _bulan.month + selisih, 1);
    });
    _muatData();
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

  @override
  Widget build(BuildContext context) {
    final selisih = _masuk - _keluar;
    return Scaffold(
      appBar: AppBar(title: const Text('Rekap Bulanan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Pemilih bulan
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: () => _geserBulan(-1),
              ),
              Text(
                '${_namaBulan[_bulan.month - 1]} ${_bulan.year}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: () => _geserBulan(1),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Ringkasan
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _baris('Pemasukan', _rupiah(_masuk), Colors.green),
                  const SizedBox(height: 8),
                  _baris('Pengeluaran', _rupiah(_keluar), Colors.red),
                  const Divider(height: 24),
                  _baris('Selisih', _rupiah(selisih),
                      selisih >= 0 ? Colors.green : Colors.red),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Pengeluaran per kategori',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (_perKategori.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('Belum ada pengeluaran bulan ini')),
            )
          else
            ..._perKategori.map((k) {
              final total = (k['total'] as num).toInt();
              final persen = _keluar == 0 ? 0.0 : total / _keluar;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(k['kategori'] as String),
                        Text('${_rupiah(total)} (${(persen * 100).round()}%)'),
                      ],
                    ),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(value: persen),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _baris(String label, String nilai, Color warna) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label),
        Text(
          nilai,
          style: TextStyle(color: warna, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}