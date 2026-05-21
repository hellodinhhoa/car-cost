import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/currency_formatter.dart';
import '../../domain/entities/user_scenario.dart';
import '../providers/app_providers.dart';
import '../widgets/disclaimer_banner.dart';

class CompareScreen extends ConsumerWidget {
  const CompareScreen({super.key, required this.scenarioIds});

  final List<String> scenarioIds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('So sánh kịch bản')),
      body: FutureBuilder<List<UserScenario>>(
        future: _loadScenarios(ref),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final scenarios = snapshot.data!;
          if (scenarios.isEmpty) {
            return const Center(child: Text('Không có kịch bản để so sánh'));
          }

          final calc = ref.read(tcoCalculatorProvider);
          final rows = scenarios.map((s) {
            final r = calc.calculate(
              purchase: s.purchase,
              operating: s.operating,
            );
            return _CompareRow(
              title: s.title,
              vehicle: s.variantDisplayName,
              tco5: r.year5.totalCostVnd,
              costPerKm: r.year5.costPerKmVnd,
            );
          }).toList();

          final minTco = rows.map((r) => r.tco5).reduce((a, b) => a < b ? a : b);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const DisclaimerBanner(),
              const SizedBox(height: 16),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('Kịch bản')),
                    DataColumn(label: Text('Xe')),
                    DataColumn(label: Text('TCO 5 năm')),
                    DataColumn(label: Text('₫/km')),
                  ],
                  rows: rows.map((r) {
                    final isBest = r.tco5 == minTco && rows.length > 1;
                    return DataRow(
                      cells: [
                        DataCell(Text(r.title)),
                        DataCell(Text(r.vehicle)),
                        DataCell(
                          Text(
                            formatVnd(r.tco5),
                            style: isBest
                                ? const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green,
                                  )
                                : null,
                          ),
                        ),
                        DataCell(Text(formatVndDouble(r.costPerKm))),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<List<UserScenario>> _loadScenarios(WidgetRef ref) async {
    final repo = await ref.read(scenarioRepositoryProvider.future);
    final ids = scenarioIds.where((id) => id.isNotEmpty).toList();
    if (ids.isEmpty) return repo.getAll();
    final list = <UserScenario>[];
    for (final id in ids.take(3)) {
      final s = await repo.getById(id);
      if (s != null) list.add(s);
    }
    return list;
  }
}

class _CompareRow {
  _CompareRow({
    required this.title,
    required this.vehicle,
    required this.tco5,
    required this.costPerKm,
  });

  final String title;
  final String vehicle;
  final int tco5;
  final double costPerKm;
}
