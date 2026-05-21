import 'dart:convert';

import 'package:uuid/uuid.dart';

import '../../domain/entities/operating_inputs.dart';
import '../../domain/entities/purchase_inputs.dart';
import '../../domain/entities/user_scenario.dart';
import '../database/car_cost_storage.dart';

class ScenarioRepository {
  ScenarioRepository(this._db);

  final CarCostStorage _db;
  final _uuid = const Uuid();

  Future<List<UserScenario>> getAll() async {
    final rows = await _db.getScenarios();
    return rows.map(_mapRow).toList();
  }

  Future<UserScenario?> getById(String id) async {
    final row = await _db.getScenarioById(id);
    return row == null ? null : _mapRow(row);
  }

  Future<UserScenario> save({
    String? id,
    required String title,
    required String variantId,
    required String variantDisplayName,
    required PurchaseInputs purchase,
    required OperatingInputs operating,
  }) async {
    final scenarioId = id ?? _uuid.v4();
    final createdAt = DateTime.now();
    await _db.insertScenario({
      'id': scenarioId,
      'title': title,
      'variant_id': variantId,
      'variant_display_name': variantDisplayName,
      'purchase_json': jsonEncode(purchase.toJson()),
      'operating_json': jsonEncode(operating.toJson()),
      'created_at': createdAt.toIso8601String(),
    });
    return UserScenario(
      id: scenarioId,
      title: title,
      variantId: variantId,
      variantDisplayName: variantDisplayName,
      purchase: purchase,
      operating: operating,
      createdAt: createdAt,
    );
  }

  Future<void> delete(String id) => _db.deleteScenario(id);

  UserScenario _mapRow(Map<String, Object?> row) {
    return UserScenario(
      id: row['id']! as String,
      title: row['title']! as String,
      variantId: row['variant_id']! as String,
      variantDisplayName: row['variant_display_name']! as String,
      purchase: PurchaseInputs.fromJson(
        jsonDecode(row['purchase_json']! as String) as Map<String, dynamic>,
      ),
      operating: OperatingInputs.fromJson(
        jsonDecode(row['operating_json']! as String) as Map<String, dynamic>,
      ),
      createdAt: DateTime.parse(row['created_at']! as String),
    );
  }
}
