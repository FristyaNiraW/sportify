import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

/// Entitas jadwal & riwayat olahraga outdoor yang disimpan lokal di SQLite (KF6)
class SavedSchedule {
  final int? id;
  final String activityName;
  final String category;
  final String icon;
  final String slotLabel;
  final String cityName;
  final double sawScore;
  final double temperature;
  final String reasonText;
  final String status; // 'Aktif' atau 'Selesai'
  final int durationSeconds;
  final int caloriesBurned;
  final DateTime createdAt;

  const SavedSchedule({
    this.id,
    required this.activityName,
    required this.category,
    required this.icon,
    required this.slotLabel,
    required this.cityName,
    required this.sawScore,
    required this.temperature,
    required this.reasonText,
    this.status = 'Aktif',
    this.durationSeconds = 0,
    this.caloriesBurned = 0,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'activity_name': activityName,
      'category': category,
      'icon': icon,
      'slot_label': slotLabel,
      'city_name': cityName,
      'saw_score': sawScore,
      'temperature': temperature,
      'reason_text': reasonText,
      'status': status,
      'duration_seconds': durationSeconds,
      'calories_burned': caloriesBurned,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory SavedSchedule.fromMap(Map<String, dynamic> map) {
    return SavedSchedule(
      id: map['id'] as int?,
      activityName: map['activity_name']?.toString() ?? '',
      category: map['category']?.toString() ?? 'Jogging',
      icon: map['icon']?.toString() ?? '🏃',
      slotLabel: map['slot_label']?.toString() ?? '06.00 WIB',
      cityName: map['city_name']?.toString() ?? 'Lowokwaru, Malang',
      sawScore: (map['saw_score'] as num?)?.toDouble() ?? 0.0,
      temperature: (map['temperature'] as num?)?.toDouble() ?? 25.0,
      reasonText: map['reason_text']?.toString() ?? '',
      status: map['status']?.toString() ?? 'Aktif',
      durationSeconds: (map['duration_seconds'] as num?)?.toInt() ?? 0,
      caloriesBurned: (map['calories_burned'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.tryParse(map['created_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}

/// Layanan penyimpanan lokal SQLite (sqflite) & SharedPreferences (KF6 / BB8)
class DatabaseService {
  static const String _dbName = 'sportify_schedules.db';
  static const int _dbVersion = 1;
  static const String _tableSchedules = 'saved_schedules';
  static const String _prefSelectedCategory = 'selected_sport_category';

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dbDir = await getDatabasesPath();
    final dbPath = p.join(dbDir, _dbName);
    _db = await openDatabase(
      dbPath,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tableSchedules (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            activity_name TEXT NOT NULL,
            category TEXT NOT NULL,
            icon TEXT NOT NULL,
            slot_label TEXT NOT NULL,
            city_name TEXT NOT NULL,
            saw_score REAL NOT NULL,
            temperature REAL NOT NULL,
            reason_text TEXT NOT NULL,
            status TEXT NOT NULL,
            duration_seconds INTEGER NOT NULL DEFAULT 0,
            calories_burned INTEGER NOT NULL DEFAULT 0,
            created_at TEXT NOT NULL
          )
        ''');
      },
    );
    return _db!;
  }

  /// Menyimpan slot jadwal atau riwayat latihan ke SQLite lokal
  Future<int> insertSchedule(SavedSchedule schedule) async {
    final db = await database;
    return db.insert(
      _tableSchedules,
      schedule.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Mengambil seluruh jadwal & riwayat latihan (berfungsi penuh secara offline)
  Future<List<SavedSchedule>> getSchedules() async {
    final db = await database;
    final rows = await db.query(
      _tableSchedules,
      orderBy: 'id DESC',
    );
    return rows.map(SavedSchedule.fromMap).toList();
  }

  /// Menandai jadwal selesai beserta durasi & kalori dari WorkoutTimerDialog
  Future<void> markScheduleCompleted({
    required int id,
    required int durationSeconds,
    required int caloriesBurned,
  }) async {
    final db = await database;
    await db.update(
      _tableSchedules,
      {
        'status': 'Selesai',
        'duration_seconds': durationSeconds,
        'calories_burned': caloriesBurned,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Menghapus jadwal dari SQLite lokal
  Future<void> deleteSchedule(int id) async {
    final db = await database;
    await db.delete(
      _tableSchedules,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Simpan preferensi filter kategori olahraga ke SharedPreferences
  Future<void> saveSelectedCategory(String category) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefSelectedCategory, category);
    } catch (_) {}
  }

  /// Muat preferensi filter kategori terakhir dari SharedPreferences
  Future<String> loadSelectedCategory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_prefSelectedCategory) ?? 'Semua';
    } catch (_) {
      return 'Semua';
    }
  }
}
