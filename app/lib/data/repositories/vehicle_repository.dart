import '../../domain/entities/car_variant.dart';
import '../database/car_cost_storage.dart';

class VehicleRepository {
  VehicleRepository(this._db);

  final CarCostStorage _db;

  Future<List<CarBrand>> getBrands() async {
    final rows = await _db.getAllBrands();
    return rows
        .map((r) => CarBrand(id: r['id']! as String, name: r['name']! as String))
        .toList();
  }

  Future<List<CarVariant>> getAllVariants() async {
    final rows = await _db.getAllVariants();
    return rows.map(_mapVariant).toList();
  }

  Future<CarVariant?> getVariantById(String id) async {
    final row = await _db.getVariantById(id);
    return row == null ? null : _mapVariant(row);
  }

  Future<List<CarVariant>> search(String query) async {
    if (query.trim().isEmpty) return getAllVariants();
    final rows = await _db.searchVariants(query.trim());
    return rows.map(_mapVariant).toList();
  }

  Future<List<CarVariant>> getVariantsByBrand(String brandId) async {
    final all = await getAllVariants();
    return all.where((v) => v.brandId == brandId).toList();
  }

  CarVariant _mapVariant(Map<String, Object?> row) {
    return CarVariant(
      id: row['id']! as String,
      modelId: row['model_id']! as String,
      brandId: row['brand_id']! as String,
      brandName: row['brand_name']! as String,
      modelName: row['model_name']! as String,
      name: row['name']! as String,
      listPriceVnd: row['list_price_vnd']! as int,
      fuelType: FuelTypeX.fromString(row['fuel_type']! as String),
      fuelConsumption: row['fuel_consumption']! as double,
      segment: row['segment']! as String,
    );
  }
}
