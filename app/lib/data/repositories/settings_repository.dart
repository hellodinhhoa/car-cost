import '../../domain/entities/app_settings.dart';
import '../database/car_cost_storage.dart';

class SettingsRepository {
  SettingsRepository(this._db);

  final CarCostStorage _db;

  Future<AppSettings> get() async {
    final json = await _db.loadSettings();
    if (json == null) return const AppSettings();
    return AppSettings.fromJson(json);
  }

  Future<void> save(AppSettings settings) async {
    await _db.saveSettings(settings.toJson());
  }
}
