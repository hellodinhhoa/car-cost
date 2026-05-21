import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'platform_init.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initPlatform();
  final showOnboarding = await shouldShowOnboarding();
  runApp(
    ProviderScope(
      child: CarCostApp(showOnboarding: showOnboarding),
    ),
  );
}
