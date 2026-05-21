import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../domain/entities/car_variant.dart';
import '../domain/entities/user_scenario.dart';
import '../presentation/screens/browse_screen.dart';
import '../presentation/screens/calculator_screen.dart';
import '../presentation/screens/compare_screen.dart';
import '../presentation/screens/home_screen.dart';
import '../presentation/screens/onboarding_screen.dart';
import '../presentation/screens/result_screen.dart';
import '../presentation/screens/scenarios_screen.dart';
import '../presentation/screens/settings_screen.dart';
import '../presentation/screens/variant_detail_screen.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

GoRouter createRouter({required bool showOnboarding}) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: showOnboarding ? '/onboarding' : '/',
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/browse',
        builder: (context, state) => const BrowseScreen(),
      ),
      GoRoute(
        path: '/variant/:id',
        builder: (context, state) {
          final variant = state.extra as CarVariant?;
          if (variant != null) {
            return VariantDetailScreen(variant: variant);
          }
          return VariantDetailScreen(variantId: state.pathParameters['id']!);
        },
      ),
      GoRoute(
        path: '/calculator',
        builder: (context, state) {
          final variant = state.extra as CarVariant;
          return CalculatorScreen(variant: variant);
        },
      ),
      GoRoute(
        path: '/result',
        builder: (context, state) => const ResultScreen(),
      ),
      GoRoute(
        path: '/scenarios',
        builder: (context, state) => const ScenariosScreen(),
      ),
      GoRoute(
        path: '/compare',
        builder: (context, state) {
          final ids = state.uri.queryParameters['ids']?.split(',') ?? [];
          return CompareScreen(scenarioIds: ids);
        },
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
}
