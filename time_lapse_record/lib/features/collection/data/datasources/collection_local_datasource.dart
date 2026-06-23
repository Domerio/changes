import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/collection_model.dart';

/// 合集本地数据源
/// 负责 SQLite 数据库的合集表操作
class CollectionLocalDataSource {
  static Database? _database;

  /// 获取数据库实例
  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  /// 初始化数据库
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'time_lapse_record.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  /// 创建数据库表
  Future<void> _onCreate(Database db, int version) async {
    // 合集表
    await db.execute('''
      CREATE TABLE collections (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        type TEXT NOT NULL,
        cover_image_path TEXT,
        photo_count INTEGER DEFAULT 0,
        baseline_template_json TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // 照片表
    await db.execute('''
      CREATE TABLE photos (
        id TEXT PRIMARY KEY,
        collection_id TEXT NOT NULL,
        image_path TEXT NOT NULL,
        aligned_image_path TEXT,
        alignment_score INTEGER,
        captured_at TEXT NOT NULL,
        alignment_params_json TEXT,
        FOREIGN KEY (collection_id) REFERENCES collections(id) ON DELETE CASCADE
      )
    ''');

    // 提醒配置表
    await db.execute('''
      CREATE TABLE reminder_configs (
        id TEXT PRIMARY KEY,
        collection_id TEXT NOT NULL,
        frequency TEXT NOT NULL,
        times TEXT NOT NULL,
        is_enabled INTEGER DEFAULT 1,
        last_triggered_at TEXT,
        FOREIGN KEY (collection_id) REFERENCES collections(id) ON DELETE CASCADE
      )
    ''');

    // 创建索引
    await db.execute(
      'CREATE INDEX idx_photos_collection_id ON photos(collection_id)',
    );
    await db.execute(
      'CREATE INDEX idx_reminder_configs_collection_id ON reminder_configs(collection_id)',
    );
  }

  /// 获取所有合集
  Future<List<CollectionModel>> getAllCollections() async {
    final db = await database;
    final maps = await db.query(
      'collections',
      orderBy: 'updated_at DESC',
    );
    return maps.map((map) => CollectionModel.fromMap(map)).toList();
  }

  /// 根据 ID 获取合集
  Future<CollectionModel?> getCollectionById(String id) async {
    final db = await database;
    final maps = await db.query(
      'collections',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return CollectionModel.fromMap(maps.first);
  }

  /// 插入合集
  Future<void> insertCollection(CollectionModel collection) async {
    final db = await database;
    await db.insert(
      'collections',
      collection.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// 更新合集
  Future<void> updateCollection(CollectionModel collection) async {
    final db = await database;
    await db.update(
      'collections',
      collection.toMap(),
      where: 'id = ?',
      whereArgs: [collection.id],
    );
  }

  /// 删除合集
  Future<void> deleteCollection(String id) async {
    final db = await database;
    await db.delete(
      'collections',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// 更新照片数量
  Future<void> updatePhotoCount(String collectionId, int count) async {
    final db = await database;
    await db.update(
      'collections',
      {
        'photo_count': count,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [collectionId],
    );
  }

  /// 更新封面图片
  Future<void> updateCoverImage(String collectionId, String? imagePath) async {
    final db = await database;
    await db.update(
      'collections',
      {
        'cover_image_path': imagePath,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [collectionId],
    );
  }
}
