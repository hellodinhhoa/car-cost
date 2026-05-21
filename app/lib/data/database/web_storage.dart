import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'car_cost_storage.dart';

/// Web/dev-browser storage: vehicles in memory, scenarios/settings in prefs.
class WebStorage implements CarCostStorage {
  WebStorage._();

  static WebStorage? _instance;
  final List<Map<String, Object?>> _brands = [];
  final List<Map<String, Object?>> _models = [];
  final List<Map<String, Object?>> _variants = [];

  static const _seededKey = 'vehicles_seeded';
  static const _scenariosKey = 'user_scenarios';
  static const _settingsKey = 'app_settings_json';

  static Future<WebStorage> open() async {
    if (_instance != null) return _instance!;
    _instance = WebStorage._();
    return _instance!;
  }

  @override
  Future<bool> isSeeded() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_seededKey) ?? false;
  }

  @override
  Future<void> markSeeded() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_seededKey, true);
  }

  @override
  Future<void> clearVehicleCatalog() async {
    _brands.clear();
    _models.clear();
    _variants.clear();
  }

  @override
  Future<void> insertBrand(String id, String name) async {
    _brands.add({'id': id, 'name': name});
  }

  @override
  Future<void> insertModel({
    required String id,
    required String brandId,
    required String name,
    required String segment,
  }) async {
    _models.add({
      'id': id,
      'brand_id': brandId,
      'name': name,
      'segment': segment,
    });
  }

  @override
  Future<void> insertVariant(Map<String, Object?> row) async {
    _variants.add(Map<String, Object?>.from(row));
  }

  @override
  Future<List<Map<String, Object?>>> getAllBrands() async {
    final sorted = List<Map<String, Object?>>.from(_brands);
    sorted.sort(
      (a, b) => (a['name']! as String).compareTo(b['name']! as String),
    );
    return sorted;
  }

  @override
  Future<List<Map<String, Object?>>> getModelsByBrand(String brandId) async {
    return _models
        .where((m) => m['brand_id'] == brandId)
        .toList()
      ..sort(
        (a, b) => (a['name']! as String).compareTo(b['name']! as String),
      );
  }

  @override
  Future<List<Map<String, Object?>>> getAllVariants() async {
    final sorted = List<Map<String, Object?>>.from(_variants);
    sorted.sort((a, b) {
      final ba = a['brand_name']! as String;
      final bb = b['brand_name']! as String;
      if (ba != bb) return ba.compareTo(bb);
      final ma = a['model_name']! as String;
      final mb = b['model_name']! as String;
      if (ma != mb) return ma.compareTo(mb);
      return (a['name']! as String).compareTo(b['name']! as String);
    });
    return sorted;
  }

  @override
  Future<Map<String, Object?>?> getVariantById(String id) async {
    for (final v in _variants) {
      if (v['id'] == id) return v;
    }
    return null;
  }

  @override
  Future<List<Map<String, Object?>>> searchVariants(String query) async {
    final q = query.toLowerCase();
    return _variants.where((v) {
      final brand = (v['brand_name']! as String).toLowerCase();
      final model = (v['model_name']! as String).toLowerCase();
      final name = (v['name']! as String).toLowerCase();
      return brand.contains(q) || model.contains(q) || name.contains(q);
    }).toList();
  }

  Future<List<Map<String, Object?>>> _loadScenariosRaw() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_scenariosKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => Map<String, Object?>.from(e as Map)).toList();
  }

  Future<void> _saveScenariosRaw(List<Map<String, Object?>> rows) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_scenariosKey, jsonEncode(rows));
  }

  @override
  Future<List<Map<String, Object?>>> getScenarios() async {
    final rows = await _loadScenariosRaw();
    rows.sort(
      (a, b) => (b['created_at']! as String)
          .compareTo(a['created_at']! as String),
    );
    return rows;
  }

  @override
  Future<void> insertScenario(Map<String, Object?> row) async {
    final rows = await _loadScenariosRaw();
    rows.removeWhere((r) => r['id'] == row['id']);
    rows.add(Map<String, Object?>.from(row));
    await _saveScenariosRaw(rows);
  }

  @override
  Future<void> deleteScenario(String id) async {
    final rows = await _loadScenariosRaw();
    rows.removeWhere((r) => r['id'] == id);
    await _saveScenariosRaw(rows);
  }

  @override
  Future<Map<String, Object?>?> getScenarioById(String id) async {
    for (final r in await _loadScenariosRaw()) {
      if (r['id'] == id) return r;
    }
    return null;
  }

  @override
  Future<Map<String, dynamic>?> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_settingsKey);
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  @override
  Future<void> saveSettings(Map<String, dynamic> settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_settingsKey, jsonEncode(settings));
  }

  /// Loads [vehicles_vn.json] into memory on first run.
  static Future<void> ensureSeedData(WebStorage storage) async {
    if (await storage.isSeeded()) return;

    final jsonStr =
        await rootBundle.loadString('assets/data/vehicles_vn.json');
    final data = jsonDecode(jsonStr) as Map<String, dynamic>;
    final brands = data['brands'] as List<dynamic>;

    await storage.clearVehicleCatalog();

    for (final brandJson in brands) {
      final brand = brandJson as Map<String, dynamic>;
      final brandId = brand['id'] as String;
      final brandName = brand['name'] as String;
      await storage.insertBrand(brandId, brandName);

      for (final modelJson in brand['models'] as List<dynamic>) {
        final model = modelJson as Map<String, dynamic>;
        final modelId = model['id'] as String;
        final segment = model['segment'] as String;
        await storage.insertModel(
          id: modelId,
          brandId: brandId,
          name: model['name'] as String,
          segment: segment,
        );

        for (final variantJson in model['variants'] as List<dynamic>) {
          final v = variantJson as Map<String, dynamic>;
          await storage.insertVariant({
            'id': v['id'] as String,
            'model_id': modelId,
            'brand_id': brandId,
            'brand_name': brandName,
            'model_name': model['name'] as String,
            'name': v['name'] as String,
            'list_price_vnd': v['listPriceVnd'] as int,
            'fuel_type': v['fuelType'] as String,
            'fuel_consumption': (v['fuelConsumption'] as num).toDouble(),
            'segment': segment,
          });
        }
      }
    }

    await storage.markSeeded();
  }
}
