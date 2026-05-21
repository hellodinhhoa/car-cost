import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/router.dart';
import 'core/theme.dart';
import 'presentation/providers/app_providers.dart';
import 'presentation/screens/onboarding_screen.dart';

class CarCostApp extends ConsumerWidget {
  const CarCostApp({
    super.key,
    required this.showOnboarding,
  });

  final bool showOnboarding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsProvider);
    final themeMode = settingsAsync.maybeWhen(
      data: (s) => themeModeFromSettings(s.themeMode),
      orElse: () => ThemeMode.system,
    );

    final router = createRouter(showOnboarding: showOnboarding);

    return MaterialApp.router(
      title: 'CarCost',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}

Future<bool> shouldShowOnboarding() async {
  final prefs = await SharedPreferences.getInstance();
  return !(prefs.getBool(OnboardingScreen.prefKey) ?? false);
}
