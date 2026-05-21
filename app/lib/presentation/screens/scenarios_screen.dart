import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/app_providers.dart';

class ScenariosScreen extends ConsumerStatefulWidget {
  const ScenariosScreen({super.key});

  @override
  ConsumerState<ScenariosScreen> createState() => _ScenariosScreenState();
}

class _ScenariosScreenState extends ConsumerState<ScenariosScreen> {
  final _selected = <String>{};

  @override
  Widget build(BuildContext context) {
    final scenariosAsync = ref.watch(scenariosProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kịch bản của tôi'),
        actions: [
          if (_selected.length >= 2)
            TextButton(
              onPressed: () {
                context.push('/compare?ids=${_selected.join(',')}');
              },
              child: Text('So sánh (${_selected.length})'),
            ),
        ],
      ),
      body: scenariosAsync.when(
        data: (scenarios) {
          if (scenarios.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Chưa có kịch bản.\nTính chi phí và nhấn "Lưu kịch bản" trên màn kết quả.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: scenarios.length,
            itemBuilder: (_, i) {
              final s = scenarios[i];
              final checked = _selected.contains(s.id);
              return Card(
                child: CheckboxListTile(
                  value: checked,
                  onChanged: (v) {
                    setState(() {
                      if (v == true) {
                        if (_selected.length < 3) _selected.add(s.id);
                      } else {
                        _selected.remove(s.id);
                      }
                    });
                  },
                  title: Text(s.title),
                  subtitle: Text(s.variantDisplayName),
                  secondary: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      final repo =
                          await ref.read(scenarioRepositoryProvider.future);
                      await repo.delete(s.id);
                      ref.invalidate(scenariosProvider);
                      setState(() => _selected.remove(s.id));
                    },
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Lỗi: $e')),
      ),
    );
  }
}
