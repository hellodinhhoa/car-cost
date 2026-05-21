/// Storage abstraction: SQLite (mobile/desktop) or in-memory + prefs (web).
abstract class CarCostStorage {
  Future<bool> isSeeded();
  Future<void> markSeeded();
  Future<void> clearVehicleCatalog();
  Future<void> insertBrand(String id, String name);
  Future<void> insertModel({
    required String id,
    required String brandId,
    required String name,
    required String segment,
  });
  Future<void> insertVariant(Map<String, Object?> row);
  Future<List<Map<String, Object?>>> getAllBrands();
  Future<List<Map<String, Object?>>> getModelsByBrand(String brandId);
  Future<List<Map<String, Object?>>> getAllVariants();
  Future<Map<String, Object?>?> getVariantById(String id);
  Future<List<Map<String, Object?>>> searchVariants(String query);
  Future<List<Map<String, Object?>>> getScenarios();
  Future<void> insertScenario(Map<String, Object?> row);
  Future<void> deleteScenario(String id);
  Future<Map<String, Object?>?> getScenarioById(String id);
  Future<Map<String, dynamic>?> loadSettings();
  Future<void> saveSettings(Map<String, dynamic> settings);
}
