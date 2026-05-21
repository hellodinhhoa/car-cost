import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/app_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scenariosAsync = ref.watch(scenariosProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('CarCost'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Ước tính chi phí mua & vận hành xe',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'So sánh tổng chi phí sở hữu (TCO) theo dòng xe phổ biến tại Việt Nam.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => context.push('/browse'),
            icon: const Icon(Icons.directions_car),
            label: const Text('Chọn xe & tính chi phí'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => context.push('/scenarios'),
            icon: const Icon(Icons.compare_arrows),
            label: const Text('Kịch bản & so sánh'),
          ),
          const SizedBox(height: 32),
          Text(
            'Kịch bản gần đây',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          scenariosAsync.when(
            data: (scenarios) {
              if (scenarios.isEmpty) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Chưa có kịch bản. Tính chi phí và lưu để so sánh.'),
                  ),
                );
              }
              return Column(
                children: scenarios.take(3).map((s) {
                  return Card(
                    child: ListTile(
                      title: Text(s.title),
                      subtitle: Text(s.variantDisplayName),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push(
                        '/compare?ids=${s.id}',
                      ),
                    ),
                  );
                }).toList(),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Lỗi: $e'),
          ),
        ],
      ),
    );
  }
}
