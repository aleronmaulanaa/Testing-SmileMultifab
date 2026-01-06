import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  // Singleton Pattern: Agar database hanya dibuka sekali selama aplikasi jalan
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  // Nama Tabel & Kolom
  static const String tableAttendance = 'attendance';
  static const String colId = 'id';
  static const String colLat = 'latitude';
  static const String colLng = 'longitude';
  static const String colTimestamp = 'timestamp';
  static const String colIsSynced = 'is_synced'; // 0 = Belum Upload, 1 = Sudah

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    // Menentukan lokasi penyimpanan di HP
    String path = join(await getDatabasesPath(), 'smile_multifab.db');
    
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        // Membuat Tabel Absensi
        await db.execute('''
          CREATE TABLE $tableAttendance (
            $colId INTEGER PRIMARY KEY AUTOINCREMENT,
            $colLat REAL,
            $colLng REAL,
            $colTimestamp TEXT,
            $colIsSynced INTEGER
          )
        ''');
      },
    );
  }

  // 1. Fungsi Insert Data (Dipakai saat Offline)
  Future<int> insertAttendance(double lat, double lng) async {
    final db = await database;
    Map<String, dynamic> data = {
      colLat: lat,
      colLng: lng,
      colTimestamp: DateTime.now().toIso8601String(),
      colIsSynced: 0, // Default 0 karena disimpan lokal dulu
    };
    return await db.insert(tableAttendance, data);
  }

  // 2. Fungsi Ambil Data yang Belum Disinkron (Untuk diupload nanti)
  Future<List<Map<String, dynamic>>> getUnsyncedData() async {
    final db = await database;
    return await db.query(
      tableAttendance,
      where: '$colIsSynced = ?',
      whereArgs: [0], // Cari yang statusnya 0
    );
  }

  // 3. Update Status setelah berhasil Upload ke Server
  Future<int> markAsSynced(int id) async {
    final db = await database;
    return await db.update(
      tableAttendance,
      {colIsSynced: 1},
      where: '$colId = ?',
      whereArgs: [id],
    );
  }
}