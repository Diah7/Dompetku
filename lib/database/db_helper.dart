import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/transaksi.dart';

class DbHelper {
  static final DbHelper instance = DbHelper._init();
  static Database? _database;

  DbHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb('dompetku.db');
    return _database!;
  }

  Future<Database> _initDb(String namaFile) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, namaFile);
    return await openDatabase(
      path,
      version: 3,
      onCreate: _buatTabel,
      onUpgrade: _migrasi,
    );
  }

  Future _buatTabel(Database db, int version) async {
    await db.execute('''
      CREATE TABLE transaksi (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tanggal TEXT NOT NULL,
        jenis TEXT NOT NULL,
        kategori TEXT NOT NULL DEFAULT 'Lainnya',
        keterangan TEXT NOT NULL,
        jumlah INTEGER NOT NULL
      )
    ''');
    await _buatTabelAnggaran(db);
  }

  Future _buatTabelAnggaran(Database db) async {
    await db.execute('''
      CREATE TABLE anggaran (
        kategori TEXT PRIMARY KEY,
        batas INTEGER NOT NULL
      )
    ''');
  }

  Future _migrasi(Database db, int versiLama, int versiBaru) async {
    if (versiLama < 2) {
      await db.execute(
        "ALTER TABLE transaksi ADD COLUMN kategori TEXT NOT NULL DEFAULT 'Lainnya'",
      );
    }
    if (versiLama < 3) {
      await _buatTabelAnggaran(db);
    }
  }

  Future<int> tambah(Transaksi t) async {
    final db = await database;
    return await db.insert('transaksi', t.toMap());
  }

  Future<List<Transaksi>> semua() async {
    final db = await database;
    final hasil = await db.query('transaksi', orderBy: 'tanggal DESC, id DESC');
    return hasil.map((m) => Transaksi.fromMap(m)).toList();
  }

  Future<int> ubah(Transaksi t) async {
    final db = await database;
    return await db.update(
      'transaksi',
      t.toMap(),
      where: 'id = ?',
      whereArgs: [t.id],
    );
  }

  Future<int> hapus(int id) async {
    final db = await database;
    return await db.delete('transaksi', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> saldo() async {
    final db = await database;
    final hasil = await db.rawQuery('''
      SELECT COALESCE(SUM(CASE WHEN jenis = 'pemasukan' THEN jumlah ELSE -jumlah END), 0) AS saldo
      FROM transaksi
    ''');
    return (hasil.first['saldo'] as num).toInt();
  }

  // Rekap satu bulan: total pemasukan dan pengeluaran
  Future<Map<String, int>> rekapBulan(int tahun, int bulan) async {
    final db = await database;
    final awal = DateTime(tahun, bulan, 1).toIso8601String();
    final akhir = DateTime(tahun, bulan + 1, 1).toIso8601String();
    final hasil = await db.rawQuery('''
      SELECT
        COALESCE(SUM(CASE WHEN jenis = 'pemasukan' THEN jumlah ELSE 0 END), 0) AS masuk,
        COALESCE(SUM(CASE WHEN jenis = 'pengeluaran' THEN jumlah ELSE 0 END), 0) AS keluar
      FROM transaksi
      WHERE tanggal >= ? AND tanggal < ?
    ''', [awal, akhir]);
    return {
      'masuk': (hasil.first['masuk'] as num).toInt(),
      'keluar': (hasil.first['keluar'] as num).toInt(),
    };
  }

  // Pengeluaran satu bulan, dikelompokkan per kategori (terbesar di atas)
  Future<List<Map<String, Object?>>> pengeluaranPerKategori(
      int tahun, int bulan) async {
    final db = await database;
    final awal = DateTime(tahun, bulan, 1).toIso8601String();
    final akhir = DateTime(tahun, bulan + 1, 1).toIso8601String();
    return await db.rawQuery('''
      SELECT kategori, SUM(jumlah) AS total
      FROM transaksi
      WHERE jenis = 'pengeluaran' AND tanggal >= ? AND tanggal < ?
      GROUP BY kategori
      ORDER BY total DESC
    ''', [awal, akhir]);
  }

  // Semua anggaran: nama kategori -> batas bulanan
  Future<Map<String, int>> semuaAnggaran() async {
    final db = await database;
    final hasil = await db.query('anggaran');
    return {
      for (final m in hasil) m['kategori'] as String: (m['batas'] as num).toInt(),
    };
  }

  // Simpan atau perbarui batas anggaran satu kategori
  Future<void> simpanAnggaran(String kategori, int batas) async {
    final db = await database;
    await db.insert(
      'anggaran',
      {'kategori': kategori, 'batas': batas},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Hapus anggaran satu kategori
  Future<void> hapusAnggaran(String kategori) async {
    final db = await database;
    await db.delete('anggaran', where: 'kategori = ?', whereArgs: [kategori]);
  }
}