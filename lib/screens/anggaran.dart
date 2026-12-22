import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../database/db_helper.dart';
import '../services/input_ribuan.dart';
import '../tema.dart';
import 'form_transaksi.dart';

class AnggaranScreen extends StatefulWidget {
  const AnggaranScreen({super.key});

  @override
  State<AnggaranScreen> createState() => _AnggaranScreenState();
}

class _AnggaranScreenState extends State<AnggaranScreen> {
  Map<String, int> _batas = {};
  Map<String, int> _terpakai = {};

  static const _namaBulan = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    final sekarang = DateTime.now();
    final batas = await DbHelper.instance.semuaAnggaran();
    final perKategori = await DbHelper.instance
        .pengeluaranPerKategori(sekarang.year, sekarang.month);
    if (!mounted) return;
    setState(() {
      _batas = batas;
      _terpakai = {
        for (final m in perKategori)
          m['kategori'] as String: (m['total'] as num).toInt(),
      };
    });
  }

  String _rupiah(int angka) => 'Rp ${RibuanFormatter.format(angka)}';

  // Dialog untuk mengatur batas satu kategori
  Future<void> _atur(String kategori) async {
    final ctrl = TextEditingController(
      text: _batas[kategori] == null
          ? ''
          : RibuanFormatter.format(_batas[kategori]!),
    );
    final hasil = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Batas $kategori'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            RibuanFormatter(),
          ],
          decoration: const InputDecoration(
            labelText: 'Batas per bulan',
            prefixText: 'Rp ',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          if (_batas.containsKey(kategori))
            TextButton(
              onPressed: () => Navigator.pop(ctx, 'hapus'),
              child: const Text('Hapus batas'),
            ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'simpan'),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (hasil == 'hapus') {
      await DbHelper.instance.hapusAnggaran(kategori);
    } else if (hasil == 'simpan') {
      final n = RibuanFormatter.baca(ctrl.text);
      if (n != null && n > 0) {
        await DbHelper.instance.simpanAnggaran(kategori, n);
      }
    }
    ctrl.dispose();
    _muat();
  }

  Widget _kartuKategori(String kategori) {
    final batas = _batas[kategori];
    final terpakai = _terpakai[kategori] ?? 0;
    final warnaIkon = Tema.warnaKategori(kategori);
    final gelap = Theme.of(context).brightness == Brightness.dark;

    Widget isi;
    if (batas == null) {
      isi = Text(
        'Belum diatur  •  terpakai ${_rupiah(terpakai)}',
        style: const TextStyle(color: Colors.grey),
      );
    } else {
      final rasio = terpakai / batas;
      final warna = rasio >= 1
          ? Tema.koral
          : rasio >= 0.8
              ? const Color(0xFFE0A100)
              : Tema.utama;
      final selisih = batas - terpakai;
      isi = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LinearProgressIndicator(
            value: rasio > 1 ? 1 : rasio,
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
            backgroundColor: Colors.grey.withAlpha(60),
            color: warna,
          ),
          const SizedBox(height: 6),
          Text('${_rupiah(terpakai)} dari ${_rupiah(batas)}'),
          Text(
            selisih >= 0
                ? 'Sisa ${_rupiah(selisih)}'
                : 'Lewat ${_rupiah(-selisih)}',
            style: TextStyle(color: warna, fontWeight: FontWeight.bold),
          ),
        ],
      );
    }

    return Card(
      elevation: 0,
      color: gelap
          ? Theme.of(context).colorScheme.surfaceContainerHigh
          : Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _atur(kategori),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: warnaIkon.withAlpha(40),
                child: Icon(Tema.ikonKategori(kategori),
                    color: warnaIkon, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      kategori,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    isi,
                  ],
                ),
              ),
              const Icon(Icons.edit_outlined, size: 18, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sekarang = DateTime.now();
    return Scaffold(
      appBar: AppBar(title: const Text('Anggaran')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '${_namaBulan[sekarang.month - 1]} ${sekarang.year}',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          const Text(
            'Ketuk kategori untuk mengatur batas pengeluaran per bulan.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 14),
          for (final k in kategoriPengeluaran) _kartuKategori(k),
        ],
      ),
    );
  }
}