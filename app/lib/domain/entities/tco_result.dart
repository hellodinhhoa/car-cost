class CostBreakdownItem {
  const CostBreakdownItem({
    required this.key,
    required this.label,
    required this.amountVnd,
  });

  final String key;
  final String label;
  final int amountVnd;
}

class YearTcoSummary {
  const YearTcoSummary({
    required this.years,
    required this.purchaseOneTimeVnd,
    required this.operatingTotalVnd,
    required this.resaleValueVnd,
    required this.totalCostVnd,
    required this.costPerKmVnd,
    required this.operatingBreakdown,
  });

  final int years;
  final int purchaseOneTimeVnd;
  final int operatingTotalVnd;
  final int resaleValueVnd;
  final int totalCostVnd;
  final double costPerKmVnd;
  final List<CostBreakdownItem> operatingBreakdown;
}

class TcoResult {
  const TcoResult({
    required this.year1,
    required this.year3,
    required this.year5,
    required this.purchaseBreakdown,
  });

  final YearTcoSummary year1;
  final YearTcoSummary year3;
  final YearTcoSummary year5;
  final List<CostBreakdownItem> purchaseBreakdown;
}
