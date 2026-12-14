class Transaksi {
  final int? id;
  final DateTime tanggal;
  final String jenis; // 'pemasukan' atau 'pengeluaran'
  final String kategori;
  final String keterangan;
  final int jumlah;

  Transaksi({
    this.id,
    required this.tanggal,
    required this.jenis,
    this.kategori = 'Lainnya',
    required this.keterangan,
    required this.jumlah,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tanggal': tanggal.toIso8601String(),
      'jenis': jenis,
      'kategori': kategori,
      'keterangan': keterangan,
      'jumlah': jumlah,
    };
  }

  factory Transaksi.fromMap(Map<String, dynamic> map) {
    return Transaksi(
      id: map['id'] as int?,
      tanggal: DateTime.parse(map['tanggal'] as String),
      jenis: map['jenis'] as String,
      kategori: (map['kategori'] as String?) ?? 'Lainnya',
      keterangan: map['keterangan'] as String,
      jumlah: map['jumlah'] as int,
    );
  }
}