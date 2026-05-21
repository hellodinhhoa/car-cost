import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/currency_formatter.dart';
import '../../domain/entities/car_variant.dart';

class VariantCard extends StatelessWidget {
  const VariantCard({super.key, required this.variant});

  final CarVariant variant;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(variant.displayName),
        subtitle: Text(
          '${variant.fuelType.label} · ${variant.fuelConsumption} ${variant.fuelUnitLabel}',
        ),
        trailing: Text(
          formatVnd(variant.listPriceVnd),
          style: Theme.of(context).textTheme.titleSmall,
        ),
        onTap: () => context.push('/variant/${variant.id}', extra: variant),
      ),
    );
  }
}
