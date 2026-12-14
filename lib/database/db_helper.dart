import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/transaksi.dart';

class DbHelper {
  static final DbHelper instance = DbHelper._init();
  static Database? _database;

  DbHelper._init();

  // Membuka database (dibuat otomatis kalau belum ada)
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb('dompetku.db');
    return _database!;
  }

  Future<Database> _initDb(String namaFile) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, namaFile);
    return await openDatabase(path, version: 1, onCreate: _buatTabel);
  }

  // Membuat tabel transaksi
  Future _buatTabel(Database db, int version) async {
    await db.execute('''
      CREATE TABLE transaksi (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tanggal TEXT NOT NULL,
        jenis TEXT NOT NULL,
        keterangan TEXT NOT NULL,
        jumlah INTEGER NOT NULL
      )
    ''');
  }

  // Tambah transaksi
  Future<int> tambah(Transaksi t) async {
    final db = await database;
    return await db.insert('transaksi', t.toMap());
  }

  // Ambil semua transaksi (terbaru di atas)
  Future<List<Transaksi>> semua() async {
    final db = await database;
    final hasil = await db.query('transaksi', orderBy: 'tanggal DESC, id DESC');
    return hasil.map((m) => Transaksi.fromMap(m)).toList();
  }

  // Ubah transaksi
  Future<int> ubah(Transaksi t) async {
    final db = await database;
    return await db.update(
      'transaksi',
      t.toMap(),
      where: 'id = ?',
      whereArgs: [t.id],
    );
  }

  // Hapus transaksi
  Future<int> hapus(int id) async {
    final db = await database;
    return await db.delete('transaksi', where: 'id = ?', whereArgs: [id]);
  }

  // Hitung total saldo (pemasukan dikurangi pengeluaran)
  Future<int> saldo() async {
    final db = await database;
    final hasil = await db.rawQuery('''
      SELECT COALESCE(SUM(CASE WHEN jenis = 'pemasukan' THEN jumlah ELSE -jumlah END), 0) AS saldo
      FROM transaksi
    ''');
    return (hasil.first['saldo'] as num).toInt();
  }
}
