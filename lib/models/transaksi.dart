class Transaksi {
  final int? id;
  final DateTime tanggal;
  final String jenis; // 'pemasukan' atau 'pengeluaran'
  final String keterangan;
  final int jumlah;

  Transaksi({
    this.id,
    required this.tanggal,
    required this.jenis,
    required this.keterangan,
    required this.jumlah,
  });

  // Mengubah objek menjadi data untuk disimpan ke SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tanggal': tanggal.toIso8601String(),
      'jenis': jenis,
      'keterangan': keterangan,
      'jumlah': jumlah,
    };
  }

  // Mengubah data dari SQLite menjadi objek
  factory Transaksi.fromMap(Map<String, dynamic> map) {
    return Transaksi(
      id: map['id'] as int?,
      tanggal: DateTime.parse(map['tanggal'] as String),
      jenis: map['jenis'] as String,
      keterangan: map['keterangan'] as String,
      jumlah: map['jumlah'] as int,
    );
  }
}
