import 'entities/operating_inputs.dart';
import 'entities/purchase_inputs.dart';
import 'entities/tco_result.dart';

/// Pure TCO calculator — no side effects, fully unit-testable.
class TcoCalculator {
  const TcoCalculator();

  TcoResult calculate({
    required PurchaseInputs purchase,
    required OperatingInputs operating,
  }) {
    final purchaseOneTime = purchase.totalOneTimeVnd;
    final purchaseBreakdown = [
      CostBreakdownItem(
        key: 'vehicle',
        label: 'Giá xe sau giảm',
        amountVnd: purchase.discountedPriceVnd,
      ),
      CostBreakdownItem(
        key: 'tax',
        label: 'Thuế trước bạ',
        amountVnd: purchase.registrationTaxVnd,
      ),
      CostBreakdownItem(
        key: 'registration',
        label: 'Phí đăng ký',
        amountVnd: purchase.registrationFeeVnd,
      ),
      if (purchase.physicalInsuranceYear1Vnd > 0)
        CostBreakdownItem(
          key: 'insurance_y1',
          label: 'BH vật chất năm 1',
          amountVnd: purchase.physicalInsuranceYear1Vnd,
        ),
      if (purchase.accessoriesVnd > 0)
        CostBreakdownItem(
          key: 'accessories',
          label: 'Phụ kiện',
          amountVnd: purchase.accessoriesVnd,
        ),
    ];

    return TcoResult(
      year1: _summaryForYears(
        years: 1,
        purchaseOneTime: purchaseOneTime,
        operating: operating,
        discountedPrice: purchase.discountedPriceVnd,
      ),
      year3: _summaryForYears(
        years: 3,
        purchaseOneTime: purchaseOneTime,
        operating: operating,
        discountedPrice: purchase.discountedPriceVnd,
      ),
      year5: _summaryForYears(
        years: 5,
        purchaseOneTime: purchaseOneTime,
        operating: operating,
        discountedPrice: purchase.discountedPriceVnd,
      ),
      purchaseBreakdown: purchaseBreakdown,
    );
  }

  YearTcoSummary _summaryForYears({
    required int years,
    required int purchaseOneTime,
    required OperatingInputs operating,
    required int discountedPrice,
  }) {
    final operatingAnnual = operating.totalAnnualVnd;
    final operatingTotal = operatingAnnual * years;
    final resale = _resaleValue(
      discountedPrice: discountedPrice,
      years: years,
      depreciationPercentPerYear: operating.depreciationPercentPerYear,
    );
    final totalCost = purchaseOneTime + operatingTotal - resale;
    final totalKm = operating.kmPerYear * years;
    final costPerKm = totalKm > 0 ? totalCost / totalKm : 0.0;

    return YearTcoSummary(
      years: years,
      purchaseOneTimeVnd: purchaseOneTime,
      operatingTotalVnd: operatingTotal,
      resaleValueVnd: resale,
      totalCostVnd: totalCost,
      costPerKmVnd: costPerKm,
      operatingBreakdown: [
        CostBreakdownItem(
          key: 'fuel',
          label: 'Nhiên liệu/điện',
          amountVnd: operating.fuelCostAnnualVnd * years,
        ),
        CostBreakdownItem(
          key: 'tnds',
          label: 'BH TNDS',
          amountVnd: operating.tndsInsuranceAnnualVnd * years,
        ),
        if (operating.physicalInsuranceAnnualVnd > 0)
          CostBreakdownItem(
            key: 'physical',
            label: 'BH vật chất',
            amountVnd: operating.physicalInsuranceAnnualVnd * years,
          ),
        CostBreakdownItem(
          key: 'maintenance',
          label: 'Bảo dưỡng',
          amountVnd: operating.maintenanceAnnualVnd * years,
        ),
        CostBreakdownItem(
          key: 'road',
          label: 'Phí đường bộ',
          amountVnd: operating.roadFeeAnnualVnd * years,
        ),
        CostBreakdownItem(
          key: 'inspection',
          label: 'Đăng kiểm',
          amountVnd: operating.inspectionAnnualVnd * years,
        ),
        if (operating.tiresAnnualVnd > 0)
          CostBreakdownItem(
            key: 'tires',
            label: 'Lốp',
            amountVnd: operating.tiresAnnualVnd * years,
          ),
        if (operating.washParkingAnnualVnd > 0)
          CostBreakdownItem(
            key: 'misc',
            label: 'Rửa/đỗ xe',
            amountVnd: operating.washParkingAnnualVnd * years,
          ),
      ],
    );
  }

  int _resaleValue({
    required int discountedPrice,
    required int years,
    required double depreciationPercentPerYear,
  }) {
    if (depreciationPercentPerYear <= 0) return 0;
    final factor = 1 - depreciationPercentPerYear / 100;
    final value = discountedPrice * _pow(factor, years);
    return value.round();
  }

  double _pow(double base, int exp) {
    var result = 1.0;
    for (var i = 0; i < exp; i++) {
      result *= base;
    }
    return result;
  }
}
