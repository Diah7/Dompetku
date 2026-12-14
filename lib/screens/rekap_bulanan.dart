import 'package:fl_chart/fl_chart.dart';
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
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static const _warna = [
    Colors.teal,
    Colors.orange,
    Colors.indigo,
    Colors.pink,
    Colors.amber,
    Colors.brown,
    Colors.cyan,
    Colors.purple,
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
    final kategori = await DbHelper.instance.pengeluaranPerKategori(
      _bulan.year,
      _bulan.month,
    );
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

  Color _warnaKe(int index) => _warna[index % _warna.length];

  @override
  Widget build(BuildContext context) {
    final selisih = _masuk - _keluar;
    return Scaffold(
      appBar: AppBar(title: const Text('Rekap Bulanan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: () => _geserBulan(-1),
              ),
              Text(
                '${_namaBulan[_bulan.month - 1]} ${_bulan.year}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: () => _geserBulan(1),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _baris('Pemasukan', _rupiah(_masuk), Colors.green),
                  const SizedBox(height: 8),
                  _baris('Pengeluaran', _rupiah(_keluar), Colors.red),
                  const Divider(height: 24),
                  _baris(
                    'Selisih',
                    _rupiah(selisih),
                    selisih >= 0 ? Colors.green : Colors.red,
                  ),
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
          else ...[
            SizedBox(
              height: 220,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 50,
                  sections: [
                    for (int i = 0; i < _perKategori.length; i++)
                      PieChartSectionData(
                        value: (_perKategori[i]['total'] as num).toDouble(),
                        color: _warnaKe(i),
                        radius: 55,
                        title:
                            '${((_perKategori[i]['total'] as num) / _keluar * 100).round()}%',
                        titleStyle: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            for (int i = 0; i < _perKategori.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: _warnaKe(i),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(_perKategori[i]['kategori'] as String),
                    ),
                    Text(
                      _rupiah((_perKategori[i]['total'] as num).toInt()),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
          ],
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