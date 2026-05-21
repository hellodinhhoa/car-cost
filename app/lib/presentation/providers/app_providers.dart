import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/car_cost_storage.dart';
import '../../data/database/open_storage.dart';
import '../../data/repositories/scenario_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/repositories/vehicle_repository.dart';
import '../../data/seed/vehicle_seed_loader.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/entities/car_variant.dart';
import '../../domain/entities/operating_inputs.dart';
import '../../domain/entities/purchase_inputs.dart';
import '../../domain/entities/user_scenario.dart';
import '../../domain/tco_calculator.dart';

final databaseProvider = FutureProvider<CarCostStorage>((ref) async {
  final db = await openCarCostStorage();
  if (!kIsWeb) {
    await VehicleSeedLoader(db).seedIfNeeded();
  }
  return db;
});

final vehicleRepositoryProvider = FutureProvider<VehicleRepository>((ref) async {
  final db = await ref.watch(databaseProvider.future);
  return VehicleRepository(db);
});

final scenarioRepositoryProvider =
    FutureProvider<ScenarioRepository>((ref) async {
  final db = await ref.watch(databaseProvider.future);
  return ScenarioRepository(db);
});

final settingsRepositoryProvider =
    FutureProvider<SettingsRepository>((ref) async {
  final db = await ref.watch(databaseProvider.future);
  return SettingsRepository(db);
});

final settingsProvider = FutureProvider<AppSettings>((ref) async {
  final repo = await ref.watch(settingsRepositoryProvider.future);
  return repo.get();
});

final variantsProvider = FutureProvider<List<CarVariant>>((ref) async {
  final repo = await ref.watch(vehicleRepositoryProvider.future);
  return repo.getAllVariants();
});

final scenariosProvider = FutureProvider<List<UserScenario>>((ref) async {
  final repo = await ref.watch(scenarioRepositoryProvider.future);
  return repo.getAll();
});

final tcoCalculatorProvider = Provider((ref) => const TcoCalculator());

class CalculatorState {
  const CalculatorState({
    required this.variant,
    required this.purchase,
    required this.operating,
  });

  final CarVariant variant;
  final PurchaseInputs purchase;
  final OperatingInputs operating;
}

final calculatorStateProvider =
    StateProvider<CalculatorState?>((ref) => null);

ThemeMode themeModeFromSettings(String mode) {
  switch (mode) {
    case 'light':
      return ThemeMode.light;
    case 'dark':
      return ThemeMode.dark;
    default:
      return ThemeMode.system;
  }
}

double fuelPriceForType(AppSettings settings, FuelType type) {
  switch (type) {
    case FuelType.diesel:
      return settings.fuelPriceDiesel;
    case FuelType.electric:
      return settings.fuelPriceElectric;
    case FuelType.hybrid:
    case FuelType.gasoline:
      return settings.fuelPriceGasoline;
  }
}

PurchaseInputs defaultPurchaseFor(CarVariant variant, AppSettings settings) {
  return PurchaseInputs(
    listPriceVnd: variant.listPriceVnd,
    registrationFeeVnd: settings.registrationFeePreset,
    registrationTaxPercent: settings.registrationTaxPercent,
  );
}

OperatingInputs defaultOperatingFor(CarVariant variant, AppSettings settings) {
  return OperatingInputs(
    kmPerYear: settings.defaultKmPerYear,
    fuelPricePerUnit: fuelPriceForType(settings, variant.fuelType),
    fuelConsumption: variant.fuelConsumption,
    fuelType: variant.fuelType,
  );
}
