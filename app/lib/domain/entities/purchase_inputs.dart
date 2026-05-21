class PurchaseInputs {
  const PurchaseInputs({
    required this.listPriceVnd,
    this.discountPercent = 0,
    this.registrationTaxPercent = 2,
    this.registrationFeeVnd = 2000000,
    this.physicalInsuranceYear1Vnd = 0,
    this.accessoriesVnd = 0,
  });

  final int listPriceVnd;
  final double discountPercent;
  final double registrationTaxPercent;
  final int registrationFeeVnd;
  final int physicalInsuranceYear1Vnd;
  final int accessoriesVnd;

  int get discountedPriceVnd =>
      (listPriceVnd * (1 - discountPercent / 100)).round();

  int get registrationTaxVnd =>
      (discountedPriceVnd * registrationTaxPercent / 100).round();

  int get totalOneTimeVnd =>
      discountedPriceVnd +
      registrationTaxVnd +
      registrationFeeVnd +
      physicalInsuranceYear1Vnd +
      accessoriesVnd;

  PurchaseInputs copyWith({
    int? listPriceVnd,
    double? discountPercent,
    double? registrationTaxPercent,
    int? registrationFeeVnd,
    int? physicalInsuranceYear1Vnd,
    int? accessoriesVnd,
  }) {
    return PurchaseInputs(
      listPriceVnd: listPriceVnd ?? this.listPriceVnd,
      discountPercent: discountPercent ?? this.discountPercent,
      registrationTaxPercent:
          registrationTaxPercent ?? this.registrationTaxPercent,
      registrationFeeVnd: registrationFeeVnd ?? this.registrationFeeVnd,
      physicalInsuranceYear1Vnd:
          physicalInsuranceYear1Vnd ?? this.physicalInsuranceYear1Vnd,
      accessoriesVnd: accessoriesVnd ?? this.accessoriesVnd,
    );
  }

  Map<String, dynamic> toJson() => {
        'listPriceVnd': listPriceVnd,
        'discountPercent': discountPercent,
        'registrationTaxPercent': registrationTaxPercent,
        'registrationFeeVnd': registrationFeeVnd,
        'physicalInsuranceYear1Vnd': physicalInsuranceYear1Vnd,
        'accessoriesVnd': accessoriesVnd,
      };

  factory PurchaseInputs.fromJson(Map<String, dynamic> json) {
    return PurchaseInputs(
      listPriceVnd: json['listPriceVnd'] as int,
      discountPercent: (json['discountPercent'] as num?)?.toDouble() ?? 0,
      registrationTaxPercent:
          (json['registrationTaxPercent'] as num?)?.toDouble() ?? 2,
      registrationFeeVnd: json['registrationFeeVnd'] as int? ?? 2000000,
      physicalInsuranceYear1Vnd:
          json['physicalInsuranceYear1Vnd'] as int? ?? 0,
      accessoriesVnd: json['accessoriesVnd'] as int? ?? 0,
    );
  }
}
