import 'package:flutter/foundation.dart';

import 'app_database.dart';
import 'car_cost_storage.dart';
import 'web_storage.dart';

Future<CarCostStorage> openCarCostStorage() async {
  if (kIsWeb) {
    final storage = await WebStorage.open();
    await WebStorage.ensureSeedData(storage);
    return storage;
  }
  return AppDatabase.open();
}
