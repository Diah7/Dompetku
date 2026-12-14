import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/transaksi.dart';

class FormTransaksiScreen extends StatefulWidget {
  // Kalau diisi, form masuk mode ubah. Kalau kosong, mode tambah.
  final Transaksi? transaksi;

  const FormTransaksiScreen({super.key, this.transaksi});

  @override
  State<FormTransaksiScreen> createState() => _FormTransaksiScreenState();
}

class _FormTransaksiScreenState extends State<FormTransaksiScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _keteranganCtrl;
  late final TextEditingController _jumlahCtrl;
  late String _jenis;
  late DateTime _tanggal;

  bool get _modeUbah => widget.transaksi != null;

  @override
  void initState() {
    super.initState();
    final t = widget.transaksi;
    _keteranganCtrl = TextEditingController(text: t?.keterangan ?? '');
    _jumlahCtrl = TextEditingController(text: t?.jumlah.toString() ?? '');
    _jenis = t?.jenis ?? 'pengeluaran';
    _tanggal = t?.tanggal ?? DateTime.now();
  }

  @override
  void dispose() {
    _keteranganCtrl.dispose();
    _jumlahCtrl.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final dipilih = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (dipilih != null) setState(() => _tanggal = dipilih);
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    final data = Transaksi(
      id: widget.transaksi?.id,
      tanggal: _tanggal,
      jenis: _jenis,
      keterangan: _keteranganCtrl.text.trim(),
      jumlah: int.parse(_jumlahCtrl.text.trim()),
    );
    if (_modeUbah) {
      await DbHelper.instance.ubah(data);
    } else {
      await DbHelper.instance.tambah(data);
    }
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_modeUbah ? 'Ubah Transaksi' : 'Tambah Transaksi'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'pemasukan', label: Text('Pemasukan')),
                ButtonSegment(value: 'pengeluaran', label: Text('Pengeluaran')),
              ],
              selected: {_jenis},
              onSelectionChanged: (s) => setState(() => _jenis = s.first),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _keteranganCtrl,
              decoration: const InputDecoration(
                labelText: 'Keterangan',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Isi keterangan' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _jumlahCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Jumlah (Rp)',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                final n = int.tryParse((v ?? '').trim());
                if (n == null || n <= 0) return 'Isi jumlah dengan angka';
                return null;
              },
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Tanggal'),
              subtitle:
                  Text('${_tanggal.day}/${_tanggal.month}/${_tanggal.year}'),
              trailing: const Icon(Icons.calendar_today),
              onTap: _pilihTanggal,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _simpan,
              child: const Padding(
                padding: EdgeInsets.all(12),
                child: Text('Simpan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}