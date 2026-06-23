import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/photo_model.dart';

/// 照片本地数据源
/// 负责 SQLite 数据库的照片表操作
class PhotoLocalDataSource {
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
      onCreate: (db, version) async {
        // 合集表
        await db.execute('''
          CREATE TABLE IF NOT EXISTS collections (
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
          CREATE TABLE IF NOT EXISTS photos (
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
      },
    );
  }

  /// 获取合集的所有照片
  Future<List<PhotoModel>> getPhotosByCollectionId(String collectionId) async {
    final db = await database;
    final maps = await db.query(
      'photos',
      where: 'collection_id = ?',
      whereArgs: [collectionId],
      orderBy: 'captured_at ASC',
    );
    return maps.map((map) => PhotoModel.fromMap(map)).toList();
  }

  /// 根据 ID 获取照片
  Future<PhotoModel?> getPhotoById(String id) async {
    final db = await database;
    final maps = await db.query(
      'photos',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return PhotoModel.fromMap(maps.first);
  }

  /// 插入照片
  Future<void> insertPhoto(PhotoModel photo) async {
    final db = await database;
    await db.insert(
      'photos',
      photo.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// 更新照片
  Future<void> updatePhoto(PhotoModel photo) async {
    final db = await database;
    await db.update(
      'photos',
      photo.toMap(),
      where: 'id = ?',
      whereArgs: [photo.id],
    );
  }

  /// 删除照片
  Future<void> deletePhoto(String id) async {
    final db = await database;
    await db.delete(
      'photos',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// 删除合集的所有照片
  Future<void> deletePhotosByCollectionId(String collectionId) async {
    final db = await database;
    await db.delete(
      'photos',
      where: 'collection_id = ?',
      whereArgs: [collectionId],
    );
  }

  /// 获取合集的最新一张照片
  Future<PhotoModel?> getLastPhoto(String collectionId) async {
    final db = await database;
    final maps = await db.query(
      'photos',
      where: 'collection_id = ?',
      whereArgs: [collectionId],
      orderBy: 'captured_at DESC',
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return PhotoModel.fromMap(maps.first);
  }
}
