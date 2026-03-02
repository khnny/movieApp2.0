import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  static const _dbName = 'popcornhub.db';
  static const _version = 3;

  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _init();
    return _db!;
  }

  static Future<Database> _init() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);
    return openDatabase(
      path,
      version: _version,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  static Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE watch_history ADD COLUMN title TEXT');
      await db.execute('ALTER TABLE watch_history ADD COLUMN poster_path TEXT');
    }
    if (oldVersion < 3) {
      try {
        await db.execute('ALTER TABLE reviews ADD COLUMN title TEXT');
      } catch (_) {}
    }
  }

  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE watchlist (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        profile_id TEXT NOT NULL,
        movie_id INTEGER NOT NULL,
        title TEXT,
        poster_path TEXT,
        added_at INTEGER NOT NULL,
        UNIQUE(profile_id, movie_id)
      )
    ''');
    await db.execute('''
      CREATE TABLE reviews (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        profile_id TEXT NOT NULL,
        movie_id INTEGER NOT NULL,
        title TEXT,
        rating INTEGER NOT NULL,
        comment TEXT,
        created_at INTEGER NOT NULL,
        UNIQUE(profile_id, movie_id)
      )
    ''');
    await db.execute('''
      CREATE TABLE watch_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        profile_id TEXT NOT NULL,
        movie_id INTEGER NOT NULL,
        title TEXT,
        poster_path TEXT,
        last_stop_time_sec INTEGER NOT NULL,
        duration_sec INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE INDEX idx_watchlist_profile ON watchlist(profile_id)
    ''');
    await db.execute('''
      CREATE INDEX idx_reviews_profile ON reviews(profile_id)
    ''');
    await db.execute('''
      CREATE INDEX idx_watch_history_profile ON watch_history(profile_id)
    ''');
  }
}
