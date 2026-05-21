import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/car_variant.dart';
import '../providers/app_providers.dart';
import '../widgets/variant_card.dart';

class BrowseScreen extends ConsumerStatefulWidget {
  const BrowseScreen({super.key});

  @override
  ConsumerState<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends ConsumerState<BrowseScreen> {
  String _query = '';
  String? _brandFilter;
  FuelType? _fuelFilter;

  @override
  Widget build(BuildContext context) {
    final variantsAsync = ref.watch(variantsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Chọn dòng xe')),
      body: variantsAsync.when(
        data: (all) {
          var list = all;
          if (_query.isNotEmpty) {
            final q = _query.toLowerCase();
            list = list
                .where(
                  (v) =>
                      v.displayName.toLowerCase().contains(q) ||
                      v.brandName.toLowerCase().contains(q),
                )
                .toList();
          }
          if (_brandFilter != null) {
            list = list.where((v) => v.brandId == _brandFilter).toList();
          }
          if (_fuelFilter != null) {
            list = list.where((v) => v.fuelType == _fuelFilter).toList();
          }

          final brands = {for (final v in all) v.brandId: v.brandName};

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Tìm hãng, dòng xe...',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    FilterChip(
                      label: const Text('Tất cả'),
                      selected: _brandFilter == null && _fuelFilter == null,
                      onSelected: (_) => setState(() {
                        _brandFilter = null;
                        _fuelFilter = null;
                      }),
                    ),
                    ...brands.entries.map(
                      (e) => Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: FilterChip(
                          label: Text(e.value),
                          selected: _brandFilter == e.key,
                          onSelected: (_) => setState(() {
                            _brandFilter = e.key;
                            _fuelFilter = null;
                          }),
                        ),
                      ),
                    ),
                    ...FuelType.values.map(
                      (f) => Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: FilterChip(
                          label: Text(f.label),
                          selected: _fuelFilter == f,
                          onSelected: (_) => setState(() {
                            _fuelFilter = f;
                            _brandFilter = null;
                          }),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  itemBuilder: (_, i) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: VariantCard(variant: list[i]),
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Lỗi: $e')),
      ),
    );
  }
}
