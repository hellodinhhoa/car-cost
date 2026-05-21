enum FuelType { gasoline, diesel, electric, hybrid }

extension FuelTypeX on FuelType {
  String get label {
    switch (this) {
      case FuelType.gasoline:
        return 'Xăng';
      case FuelType.diesel:
        return 'Dầu';
      case FuelType.electric:
        return 'Điện';
      case FuelType.hybrid:
        return 'Hybrid';
    }
  }

  static FuelType fromString(String value) {
    switch (value) {
      case 'diesel':
        return FuelType.diesel;
      case 'electric':
        return FuelType.electric;
      case 'hybrid':
        return FuelType.hybrid;
      default:
        return FuelType.gasoline;
    }
  }

  String get storageKey => name;
}

class CarBrand {
  const CarBrand({required this.id, required this.name});

  final String id;
  final String name;
}

class CarModel {
  const CarModel({
    required this.id,
    required this.brandId,
    required this.name,
    required this.segment,
  });

  final String id;
  final String brandId;
  final String name;
  final String segment;
}

class CarVariant {
  const CarVariant({
    required this.id,
    required this.modelId,
    required this.brandId,
    required this.brandName,
    required this.modelName,
    required this.name,
    required this.listPriceVnd,
    required this.fuelType,
    required this.fuelConsumption,
    required this.segment,
  });

  final String id;
  final String modelId;
  final String brandId;
  final String brandName;
  final String modelName;
  final String name;
  final int listPriceVnd;
  final FuelType fuelType;
  final double fuelConsumption;
  final String segment;

  String get displayName => '$brandName $modelName $name';

  String get fuelUnitLabel {
    switch (fuelType) {
      case FuelType.electric:
        return 'kWh/100km';
      default:
        return 'L/100km';
    }
  }
}
