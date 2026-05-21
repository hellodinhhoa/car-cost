import 'dart:convert';

import 'package:flutter/services.dart';

import '../database/car_cost_storage.dart';

class VehicleSeedLoader {
  VehicleSeedLoader(this._db);

  final CarCostStorage _db;

  Future<void> seedIfNeeded() async {
    if (await _db.isSeeded()) return;

    final jsonStr =
        await rootBundle.loadString('assets/data/vehicles_vn.json');
    final data = jsonDecode(jsonStr) as Map<String, dynamic>;
    final brands = data['brands'] as List<dynamic>;

    await _db.clearVehicleCatalog();

    for (final brandJson in brands) {
      final brand = brandJson as Map<String, dynamic>;
      final brandId = brand['id'] as String;
      final brandName = brand['name'] as String;
      await _db.insertBrand(brandId, brandName);

      for (final modelJson in brand['models'] as List<dynamic>) {
        final model = modelJson as Map<String, dynamic>;
        final modelId = model['id'] as String;
        final segment = model['segment'] as String;
        await _db.insertModel(
          id: modelId,
          brandId: brandId,
          name: model['name'] as String,
          segment: segment,
        );

        for (final variantJson in model['variants'] as List<dynamic>) {
          final v = variantJson as Map<String, dynamic>;
          await _db.insertVariant({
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

    await _db.markSeeded();
  }
}
