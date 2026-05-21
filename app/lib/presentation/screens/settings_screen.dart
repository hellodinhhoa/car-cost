import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants.dart';
import '../../domain/entities/app_settings.dart';
import '../providers/app_providers.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  AppSettings? _draft;

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Cài đặt')),
      body: settingsAsync.when(
        data: (settings) {
          _draft ??= settings;
          final d = _draft!;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('Mặc định tính toán',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              ListTile(
                title: const Text('Km chạy / năm'),
                subtitle: Slider(
                  value: d.defaultKmPerYear.toDouble(),
                  min: 5000,
                  max: 50000,
                  divisions: 45,
                  label: '${d.defaultKmPerYear} km',
                  onChanged: (v) => setState(() {
                    _draft = d.copyWith(defaultKmPerYear: v.round());
                  }),
                ),
              ),
              TextFormField(
                initialValue: d.fuelPriceGasoline.toStringAsFixed(0),
                decoration: const InputDecoration(
                  labelText: 'Giá xăng (₫/L)',
                ),
                keyboardType: TextInputType.number,
                onChanged: (t) {
                  final v = double.tryParse(t);
                  if (v != null) {
                    setState(() => _draft = d.copyWith(fuelPriceGasoline: v));
                  }
                },
              ),
              const SizedBox(height: 8),
              TextFormField(
                initialValue: d.fuelPriceDiesel.toStringAsFixed(0),
                decoration: const InputDecoration(
                  labelText: 'Giá dầu (₫/L)',
                ),
                keyboardType: TextInputType.number,
                onChanged: (t) {
                  final v = double.tryParse(t);
                  if (v != null) {
                    setState(() => _draft = d.copyWith(fuelPriceDiesel: v));
                  }
                },
              ),
              const SizedBox(height: 8),
              TextFormField(
                initialValue: d.fuelPriceElectric.toStringAsFixed(0),
                decoration: const InputDecoration(
                  labelText: 'Giá điện (₫/kWh)',
                ),
                keyboardType: TextInputType.number,
                onChanged: (t) {
                  final v = double.tryParse(t);
                  if (v != null) {
                    setState(() => _draft = d.copyWith(fuelPriceElectric: v));
                  }
                },
              ),
              const SizedBox(height: 8),
              TextFormField(
                initialValue: d.registrationFeePreset.toString(),
                decoration: const InputDecoration(
                  labelText: 'Phí đăng ký mặc định (₫)',
                ),
                keyboardType: TextInputType.number,
                onChanged: (t) {
                  final v = int.tryParse(t);
                  if (v != null) {
                    setState(() => _draft = d.copyWith(registrationFeePreset: v));
                  }
                },
              ),
              const SizedBox(height: 24),
              Text('Giao diện',
                  style: Theme.of(context).textTheme.titleMedium),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'system', label: Text('Hệ thống')),
                  ButtonSegment(value: 'light', label: Text('Sáng')),
                  ButtonSegment(value: 'dark', label: Text('Tối')),
                ],
                selected: {d.themeMode},
                onSelectionChanged: (s) {
                  setState(() => _draft = d.copyWith(themeMode: s.first));
                },
              ),
              const SizedBox(height: 24),
              ListTile(
                title: const Text('Chính sách quyền riêng tư'),
                trailing: const Icon(Icons.open_in_new),
                onTap: () async {
                  final uri = Uri.parse(AppConstants.privacyPolicyUrl);
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  }
                },
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () async {
                  final repo =
                      await ref.read(settingsRepositoryProvider.future);
                  await repo.save(_draft!);
                  ref.invalidate(settingsProvider);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Đã lưu cài đặt')),
                    );
                  }
                },
                child: const Text('Lưu cài đặt'),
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
