import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/constants.dart';
import '../../core/utils/currency_formatter.dart';
import '../../domain/entities/tco_result.dart';
import '../providers/app_providers.dart';
import '../widgets/disclaimer_banner.dart';

class ResultScreen extends ConsumerWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final calc = ref.watch(calculatorStateProvider);
    if (calc == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Kết quả')),
        body: const Center(child: Text('Chưa có dữ liệu tính toán')),
      );
    }

    final result = ref.read(tcoCalculatorProvider).calculate(
          purchase: calc.purchase,
          operating: calc.operating,
        );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kết quả TCO'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => _share(result, calc.variant.displayName),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            calc.variant.displayName,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          const DisclaimerBanner(),
          const SizedBox(height: 16),
          _yearCard(context, 'Năm 1', result.year1),
          const SizedBox(height: 12),
          _yearCard(context, '3 năm', result.year3),
          const SizedBox(height: 12),
          _yearCard(context, '5 năm', result.year5),
          const SizedBox(height: 16),
          Text('Chi phí vận hành (5 năm)',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          SizedBox(
            height: 200,
            child: _donutChart(result.year5.operatingBreakdown),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => _saveScenario(context, ref, calc),
            icon: const Icon(Icons.bookmark_add_outlined),
            label: const Text('Lưu kịch bản'),
          ),
        ],
      ),
    );
  }

  Widget _yearCard(BuildContext context, String title, YearTcoSummary s) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            _line('Chi phí mua', formatVnd(s.purchaseOneTimeVnd)),
            _line('Vận hành', formatVnd(s.operatingTotalVnd)),
            _line('Giá trị bán lại', '- ${formatVnd(s.resaleValueVnd)}'),
            const Divider(),
            _line(
              'Tổng TCO',
              formatVnd(s.totalCostVnd),
              bold: true,
            ),
            _line(
              'Chi phí / km',
              '${formatVndDouble(s.costPerKmVnd)}/km',
            ),
          ],
        ),
      ),
    );
  }

  Widget _line(String label, String value, {bool bold = false}) {
    final style = bold
        ? const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
        : null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(value, style: style),
        ],
      ),
    );
  }

  Widget _donutChart(List<CostBreakdownItem> items) {
    final total = items.fold<int>(0, (s, i) => s + i.amountVnd);
    if (total == 0) return const Center(child: Text('Không có dữ liệu'));

    final colors = [
      Colors.blue,
      Colors.orange,
      Colors.green,
      Colors.purple,
      Colors.teal,
      Colors.red,
      Colors.amber,
    ];

    return PieChart(
      PieChartData(
        sectionsSpace: 2,
        centerSpaceRadius: 40,
        sections: [
          for (var i = 0; i < items.length; i++)
            PieChartSectionData(
              value: items[i].amountVnd.toDouble(),
              title: '${(items[i].amountVnd / total * 100).round()}%',
              color: colors[i % colors.length],
              radius: 50,
              titleStyle: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _saveScenario(
    BuildContext context,
    WidgetRef ref,
    CalculatorState calc,
  ) async {
    final titleController = TextEditingController(
      text: calc.variant.displayName,
    );
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Lưu kịch bản'),
        content: TextField(
          controller: titleController,
          decoration: const InputDecoration(labelText: 'Tên kịch bản'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;

    final repo = await ref.read(scenarioRepositoryProvider.future);
    await repo.save(
      title: titleController.text.trim().isEmpty
          ? calc.variant.displayName
          : titleController.text.trim(),
      variantId: calc.variant.id,
      variantDisplayName: calc.variant.displayName,
      purchase: calc.purchase,
      operating: calc.operating,
    );
    ref.invalidate(scenariosProvider);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã lưu kịch bản')),
      );
      context.go('/scenarios');
    }
  }

  void _share(TcoResult result, String name) {
    final text = '''
CarCost — $name

TCO 5 năm: ${formatVnd(result.year5.totalCostVnd)}
Chi phí/km: ${formatVndDouble(result.year5.costPerKmVnd)}

${AppConstants.disclaimer}
''';
    Share.share(text);
  }
}
