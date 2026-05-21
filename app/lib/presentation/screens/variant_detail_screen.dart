import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/currency_formatter.dart';
import '../../domain/entities/car_variant.dart';
import '../providers/app_providers.dart';

class VariantDetailScreen extends ConsumerWidget {
  const VariantDetailScreen({
    super.key,
    this.variant,
    this.variantId,
  }) : assert(variant != null || variantId != null);

  final CarVariant? variant;
  final String? variantId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (variant != null) {
      return _buildContent(context, ref, variant!);
    }

    return FutureBuilder(
      future: ref.read(vehicleRepositoryProvider.future).then(
            (repo) => repo.getVariantById(variantId!),
          ),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final v = snapshot.data;
        if (v == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Không tìm thấy xe')),
          );
        }
        return _buildContent(context, ref, v);
      },
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    CarVariant v,
  ) {
    return Scaffold(
      appBar: AppBar(title: Text(v.displayName)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _row('Hãng', v.brandName),
                  _row('Dòng', v.modelName),
                  _row('Phiên bản', v.name),
                  _row('Phân khúc', v.segment),
                  _row('Giá niêm yết', formatVnd(v.listPriceVnd)),
                  _row(
                    'Nhiên liệu',
                    '${v.fuelType.label} · ${v.fuelConsumption} ${v.fuelUnitLabel}',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () {
              final settings = ref.read(settingsProvider).valueOrNull;
              if (settings != null) {
                ref.read(calculatorStateProvider.notifier).state =
                    CalculatorState(
                  variant: v,
                  purchase: defaultPurchaseFor(v, settings),
                  operating: defaultOperatingFor(v, settings),
                );
              }
              context.push('/calculator', extra: v);
            },
            child: const Text('Tính chi phí sở hữu'),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
