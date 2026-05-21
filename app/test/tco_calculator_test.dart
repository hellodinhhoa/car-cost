import 'package:carcost/domain/entities/car_variant.dart';
import 'package:carcost/domain/entities/operating_inputs.dart';
import 'package:carcost/domain/entities/purchase_inputs.dart';
import 'package:carcost/domain/tco_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const calculator = TcoCalculator();

  group('PurchaseInputs', () {
    test('applies discount before tax', () {
      const p = PurchaseInputs(
        listPriceVnd: 500000000,
        discountPercent: 10,
        registrationTaxPercent: 2,
        registrationFeeVnd: 2000000,
      );
      expect(p.discountedPriceVnd, 450000000);
      expect(p.registrationTaxVnd, 9000000);
      expect(p.totalOneTimeVnd, 461000000);
    });

    test('includes optional costs', () {
      const p = PurchaseInputs(
        listPriceVnd: 100000000,
        physicalInsuranceYear1Vnd: 5000000,
        accessoriesVnd: 3000000,
      );
      expect(p.totalOneTimeVnd, 108000000);
    });
  });

  group('OperatingInputs', () {
    test('fuel cost for gasoline', () {
      const o = OperatingInputs(
        kmPerYear: 15000,
        fuelPricePerUnit: 23500,
        fuelConsumption: 6.0,
        fuelType: FuelType.gasoline,
      );
      // 15000 * 6 / 100 = 900 L * 23500
      expect(o.fuelCostAnnualVnd, 21150000);
    });

    test('fuel cost for electric kWh', () {
      const o = OperatingInputs(
        kmPerYear: 10000,
        fuelPricePerUnit: 3200,
        fuelConsumption: 18.0,
        fuelType: FuelType.electric,
      );
      // 10000 * 18 / 100 = 1800 kWh * 3200
      expect(o.fuelCostAnnualVnd, 5760000);
    });

    test('total annual sums all operating lines', () {
      const o = OperatingInputs(
        kmPerYear: 15000,
        fuelPricePerUnit: 23500,
        fuelConsumption: 6.0,
        fuelType: FuelType.gasoline,
        tndsInsuranceAnnualVnd: 480700,
        maintenanceAnnualVnd: 5000000,
        roadFeeAnnualVnd: 1560000,
        inspectionAnnualVnd: 340000,
      );
      expect(
        o.totalAnnualVnd,
        o.fuelCostAnnualVnd + 480700 + 5000000 + 1560000 + 340000,
      );
    });
  });

  group('TcoCalculator', () {
    const purchase = PurchaseInputs(
      listPriceVnd: 500000000,
      discountPercent: 0,
      registrationTaxPercent: 2,
      registrationFeeVnd: 2000000,
    );
    const operating = OperatingInputs(
      kmPerYear: 15000,
      fuelPricePerUnit: 23500,
      fuelConsumption: 6.0,
      fuelType: FuelType.gasoline,
      tndsInsuranceAnnualVnd: 480700,
      maintenanceAnnualVnd: 5000000,
      roadFeeAnnualVnd: 1560000,
      inspectionAnnualVnd: 340000,
      depreciationPercentPerYear: 10,
    );

    test('year1 includes purchase one-time', () {
      final r = calculator.calculate(purchase: purchase, operating: operating);
      expect(r.year1.purchaseOneTimeVnd, purchase.totalOneTimeVnd);
      expect(r.year1.years, 1);
    });

    test('year3 operating is 3x annual', () {
      final r = calculator.calculate(purchase: purchase, operating: operating);
      expect(r.year3.operatingTotalVnd, operating.totalAnnualVnd * 3);
    });

    test('year5 total subtracts resale value', () {
      final r = calculator.calculate(purchase: purchase, operating: operating);
      expect(r.year5.resaleValueVnd, greaterThan(0));
      expect(
        r.year5.totalCostVnd,
        r.year5.purchaseOneTimeVnd +
            r.year5.operatingTotalVnd -
            r.year5.resaleValueVnd,
      );
    });

    test('cost per km divides by total km', () {
      final r = calculator.calculate(purchase: purchase, operating: operating);
      final expected = r.year5.totalCostVnd / (15000 * 5);
      expect(r.year5.costPerKmVnd, closeTo(expected, 0.01));
    });

    test('zero depreciation yields zero resale', () {
      final r = calculator.calculate(
        purchase: purchase,
        operating: operating.copyWith(depreciationPercentPerYear: 0),
      );
      expect(r.year5.resaleValueVnd, 0);
    });

    test('purchase breakdown lists main items', () {
      final r = calculator.calculate(purchase: purchase, operating: operating);
      expect(r.purchaseBreakdown.length, greaterThanOrEqualTo(3));
      expect(
        r.purchaseBreakdown.any((i) => i.key == 'vehicle'),
        isTrue,
      );
    });

    test('higher km increases operating total', () {
      final low = calculator.calculate(
        purchase: purchase,
        operating: operating.copyWith(kmPerYear: 10000),
      );
      final high = calculator.calculate(
        purchase: purchase,
        operating: operating.copyWith(kmPerYear: 30000),
      );
      expect(
        high.year3.operatingTotalVnd,
        greaterThan(low.year3.operatingTotalVnd),
      );
    });

    test('higher discount lowers purchase one-time', () {
      final noDisc = calculator.calculate(
        purchase: purchase,
        operating: operating,
      );
      final disc = calculator.calculate(
        purchase: purchase.copyWith(discountPercent: 15),
        operating: operating,
      );
      expect(
        disc.year1.purchaseOneTimeVnd,
        lessThan(noDisc.year1.purchaseOneTimeVnd),
      );
    });
  });
}
