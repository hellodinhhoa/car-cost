import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'car_cost_storage.dart';

class AppDatabase implements CarCostStorage {
  AppDatabase._();
  static AppDatabase? _instance;
  static Database? _db;

  static Future<AppDatabase> open() async {
    if (_instance != null) return _instance!;
    _instance = AppDatabase._();
    final dbPath = await getDatabasesPath();
    _db = await openDatabase(
      p.join(dbPath, 'carcost.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE car_brands (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE car_models (
            id TEXT PRIMARY KEY,
            brand_id TEXT NOT NULL,
            name TEXT NOT NULL,
            segment TEXT NOT NULL,
            FOREIGN KEY (brand_id) REFERENCES car_brands(id)
          )
        ''');
        await db.execute('''
          CREATE TABLE car_variants (
            id TEXT PRIMARY KEY,
            model_id TEXT NOT NULL,
            brand_id TEXT NOT NULL,
            brand_name TEXT NOT NULL,
            model_name TEXT NOT NULL,
            name TEXT NOT NULL,
            list_price_vnd INTEGER NOT NULL,
            fuel_type TEXT NOT NULL,
            fuel_consumption REAL NOT NULL,
            segment TEXT NOT NULL,
            FOREIGN KEY (model_id) REFERENCES car_models(id)
          )
        ''');
        await db.execute('''
          CREATE TABLE user_scenarios (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            variant_id TEXT NOT NULL,
            variant_display_name TEXT NOT NULL,
            purchase_json TEXT NOT NULL,
            operating_json TEXT NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE app_settings (
            id INTEGER PRIMARY KEY,
            settings_json TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE meta (
            key TEXT PRIMARY KEY,
            value TEXT NOT NULL
          )
        ''');
      },
    );
    return _instance!;
  }

  Database get database {
    final db = _db;
    if (db == null) throw StateError('Database not opened');
    return db;
  }

  Future<bool> isSeeded() async {
    final rows = await database.query(
      'meta',
      where: 'key = ?',
      whereArgs: ['vehicles_seeded'],
    );
    return rows.isNotEmpty && rows.first['value'] == '1';
  }

  Future<void> markSeeded() async {
    await database.insert(
      'meta',
      {'key': 'vehicles_seeded', 'value': '1'},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> clearVehicleCatalog() async {
    await database.delete('car_variants');
    await database.delete('car_models');
    await database.delete('car_brands');
  }

  Future<void> insertBrand(String id, String name) async {
    await database.insert('car_brands', {'id': id, 'name': name});
  }

  Future<void> insertModel({
    required String id,
    required String brandId,
    required String name,
    required String segment,
  }) async {
    await database.insert('car_models', {
      'id': id,
      'brand_id': brandId,
      'name': name,
      'segment': segment,
    });
  }

  Future<void> insertVariant(Map<String, Object?> row) async {
    await database.insert('car_variants', row);
  }

  Future<List<Map<String, Object?>>> getAllBrands() =>
      database.query('car_brands', orderBy: 'name ASC');

  Future<List<Map<String, Object?>>> getModelsByBrand(String brandId) =>
      database.query(
        'car_models',
        where: 'brand_id = ?',
        whereArgs: [brandId],
        orderBy: 'name ASC',
      );

  Future<List<Map<String, Object?>>> getAllVariants() =>
      database.query('car_variants', orderBy: 'brand_name, model_name, name');

  Future<Map<String, Object?>?> getVariantById(String id) async {
    final rows = await database.query(
      'car_variants',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<List<Map<String, Object?>>> searchVariants(String query) {
    final q = '%${query.toLowerCase()}%';
    return database.query(
      'car_variants',
      where:
          'LOWER(brand_name) LIKE ? OR LOWER(model_name) LIKE ? OR LOWER(name) LIKE ?',
      whereArgs: [q, q, q],
      orderBy: 'brand_name, model_name',
    );
  }

  Future<List<Map<String, Object?>>> getScenarios() => database.query(
        'user_scenarios',
        orderBy: 'created_at DESC',
      );

  Future<void> insertScenario(Map<String, Object?> row) async {
    await database.insert('user_scenarios', row);
  }

  Future<void> deleteScenario(String id) async {
    await database.delete(
      'user_scenarios',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<Map<String, Object?>?> getScenarioById(String id) async {
    final rows = await database.query(
      'user_scenarios',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<Map<String, dynamic>?> loadSettings() async {
    final rows = await database.query('app_settings', where: 'id = 1');
    if (rows.isEmpty) return null;
    return jsonDecode(rows.first['settings_json'] as String)
        as Map<String, dynamic>;
  }

  Future<void> saveSettings(Map<String, dynamic> settings) async {
    await database.insert(
      'app_settings',
      {'id': 1, 'settings_json': jsonEncode(settings)},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
