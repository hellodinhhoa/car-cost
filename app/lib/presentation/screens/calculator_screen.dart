import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/app_settings.dart';
import '../../domain/entities/car_variant.dart';
import '../../domain/entities/operating_inputs.dart';
import '../../domain/entities/purchase_inputs.dart';
import '../providers/app_providers.dart';
import '../widgets/money_field.dart';

class CalculatorScreen extends ConsumerStatefulWidget {
  const CalculatorScreen({super.key, required this.variant});

  final CarVariant variant;

  @override
  ConsumerState<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends ConsumerState<CalculatorScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  late PurchaseInputs _purchase;
  late OperatingInputs _operating;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    final existing = ref.read(calculatorStateProvider);
    if (existing != null && existing.variant.id == widget.variant.id) {
      _purchase = existing.purchase;
      _operating = existing.operating;
    } else {
      final settings = ref.read(settingsProvider).valueOrNull;
      final s = settings ?? const AppSettings();
      _purchase = defaultPurchaseFor(widget.variant, s);
      _operating = defaultOperatingFor(widget.variant, s);
    }
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _syncState() {
    ref.read(calculatorStateProvider.notifier).state = CalculatorState(
      variant: widget.variant,
      purchase: _purchase,
      operating: _operating,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.variant.displayName),
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'Mua xe'),
            Tab(text: 'Vận hành'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _purchaseTab(),
          _operatingTab(),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: () {
              _syncState();
              context.push('/result');
            },
            child: const Text('Xem kết quả TCO'),
          ),
        ),
      ),
    );
  }

  Widget _purchaseTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        MoneyField(
          label: 'Giá niêm yết',
          value: _purchase.listPriceVnd,
          onChanged: (v) => setState(() {
            _purchase = _purchase.copyWith(listPriceVnd: v);
          }),
        ),
        const SizedBox(height: 12),
        _slider(
          'Giảm giá / khuyến mãi',
          _purchase.discountPercent,
          0,
          30,
          '%',
          (v) => setState(() {
            _purchase = _purchase.copyWith(discountPercent: v);
          }),
        ),
        const SizedBox(height: 12),
        _slider(
          'Thuế trước bạ',
          _purchase.registrationTaxPercent,
          0,
          10,
          '%',
          (v) => setState(() {
            _purchase = _purchase.copyWith(registrationTaxPercent: v);
          }),
        ),
        const SizedBox(height: 12),
        MoneyField(
          label: 'Phí đăng ký',
          value: _purchase.registrationFeeVnd,
          onChanged: (v) => setState(() {
            _purchase = _purchase.copyWith(registrationFeeVnd: v);
          }),
        ),
        const SizedBox(height: 12),
        MoneyField(
          label: 'BH vật chất năm 1',
          value: _purchase.physicalInsuranceYear1Vnd,
          onChanged: (v) => setState(() {
            _purchase = _purchase.copyWith(physicalInsuranceYear1Vnd: v);
          }),
        ),
        const SizedBox(height: 12),
        MoneyField(
          label: 'Phụ kiện / lắp đặt',
          value: _purchase.accessoriesVnd,
          onChanged: (v) => setState(() {
            _purchase = _purchase.copyWith(accessoriesVnd: v);
          }),
        ),
      ],
    );
  }

  Widget _operatingTab() {
    final fuelLabel = widget.variant.fuelType == FuelType.electric
        ? 'Giá điện (₫/kWh)'
        : 'Giá nhiên liệu (₫/L)';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _sliderInt(
          'Km chạy / năm',
          _operating.kmPerYear,
          5000,
          50000,
          'km',
          (v) => setState(() {
            _operating = _operating.copyWith(kmPerYear: v);
          }),
        ),
        const SizedBox(height: 12),
        TextFormField(
          initialValue: _operating.fuelPricePerUnit.toStringAsFixed(0),
          decoration: InputDecoration(labelText: fuelLabel),
          keyboardType: TextInputType.number,
          onChanged: (t) {
            final v = double.tryParse(t) ?? _operating.fuelPricePerUnit;
            setState(() {
              _operating = _operating.copyWith(fuelPricePerUnit: v);
            });
          },
        ),
        const SizedBox(height: 12),
        Text(
          'Tiêu thao: ${_operating.fuelConsumption} ${widget.variant.fuelUnitLabel}',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 12),
        MoneyField(
          label: 'BH TNDS / năm',
          value: _operating.tndsInsuranceAnnualVnd,
          onChanged: (v) => setState(() {
            _operating = _operating.copyWith(tndsInsuranceAnnualVnd: v);
          }),
        ),
        const SizedBox(height: 12),
        MoneyField(
          label: 'BH vật chất / năm',
          value: _operating.physicalInsuranceAnnualVnd,
          onChanged: (v) => setState(() {
            _operating = _operating.copyWith(physicalInsuranceAnnualVnd: v);
          }),
        ),
        const SizedBox(height: 12),
        MoneyField(
          label: 'Bảo dưỡng / năm',
          value: _operating.maintenanceAnnualVnd,
          onChanged: (v) => setState(() {
            _operating = _operating.copyWith(maintenanceAnnualVnd: v);
          }),
        ),
        const SizedBox(height: 12),
        MoneyField(
          label: 'Phí đường bộ / năm',
          value: _operating.roadFeeAnnualVnd,
          onChanged: (v) => setState(() {
            _operating = _operating.copyWith(roadFeeAnnualVnd: v);
          }),
        ),
        const SizedBox(height: 12),
        MoneyField(
          label: 'Đăng kiểm / năm',
          value: _operating.inspectionAnnualVnd,
          onChanged: (v) => setState(() {
            _operating = _operating.copyWith(inspectionAnnualVnd: v);
          }),
        ),
        const SizedBox(height: 12),
        _slider(
          'Khấu hao / năm',
          _operating.depreciationPercentPerYear,
          0,
          25,
          '%',
          (v) => setState(() {
            _operating = _operating.copyWith(depreciationPercentPerYear: v);
          }),
        ),
      ],
    );
  }

  Widget _slider(
    String label,
    double value,
    double min,
    double max,
    String suffix,
    ValueChanged<double> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label: ${value.toStringAsFixed(1)}$suffix'),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: ((max - min) * 2).round(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _sliderInt(
    String label,
    int value,
    int min,
    int max,
    String suffix,
    ValueChanged<int> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label: $value $suffix'),
        Slider(
          value: value.toDouble().clamp(min.toDouble(), max.toDouble()),
          min: min.toDouble(),
          max: max.toDouble(),
          divisions: (max - min) ~/ 1000,
          onChanged: (v) => onChanged(v.round()),
        ),
      ],
    );
  }
}
