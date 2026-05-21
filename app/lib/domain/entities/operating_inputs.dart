import 'car_variant.dart';

class OperatingInputs {
  const OperatingInputs({
    required this.kmPerYear,
    required this.fuelPricePerUnit,
    required this.fuelConsumption,
    required this.fuelType,
    this.tndsInsuranceAnnualVnd = 480700,
    this.physicalInsuranceAnnualVnd = 0,
    this.maintenanceAnnualVnd = 5000000,
    this.roadFeeAnnualVnd = 1560000,
    this.inspectionAnnualVnd = 340000,
    this.tiresAnnualVnd = 0,
    this.washParkingAnnualVnd = 0,
    this.depreciationPercentPerYear = 10,
  });

  final int kmPerYear;
  final double fuelPricePerUnit;
  final double fuelConsumption;
  final FuelType fuelType;
  final int tndsInsuranceAnnualVnd;
  final int physicalInsuranceAnnualVnd;
  final int maintenanceAnnualVnd;
  final int roadFeeAnnualVnd;
  final int inspectionAnnualVnd;
  final int tiresAnnualVnd;
  final int washParkingAnnualVnd;
  final double depreciationPercentPerYear;

  int get fuelCostAnnualVnd {
    final litersOrKwh = kmPerYear * fuelConsumption / 100;
    return (litersOrKwh * fuelPricePerUnit).round();
  }

  int get totalAnnualVnd =>
      fuelCostAnnualVnd +
      tndsInsuranceAnnualVnd +
      physicalInsuranceAnnualVnd +
      maintenanceAnnualVnd +
      roadFeeAnnualVnd +
      inspectionAnnualVnd +
      tiresAnnualVnd +
      washParkingAnnualVnd;

  OperatingInputs copyWith({
    int? kmPerYear,
    double? fuelPricePerUnit,
    double? fuelConsumption,
    FuelType? fuelType,
    int? tndsInsuranceAnnualVnd,
    int? physicalInsuranceAnnualVnd,
    int? maintenanceAnnualVnd,
    int? roadFeeAnnualVnd,
    int? inspectionAnnualVnd,
    int? tiresAnnualVnd,
    int? washParkingAnnualVnd,
    double? depreciationPercentPerYear,
  }) {
    return OperatingInputs(
      kmPerYear: kmPerYear ?? this.kmPerYear,
      fuelPricePerUnit: fuelPricePerUnit ?? this.fuelPricePerUnit,
      fuelConsumption: fuelConsumption ?? this.fuelConsumption,
      fuelType: fuelType ?? this.fuelType,
      tndsInsuranceAnnualVnd:
          tndsInsuranceAnnualVnd ?? this.tndsInsuranceAnnualVnd,
      physicalInsuranceAnnualVnd:
          physicalInsuranceAnnualVnd ?? this.physicalInsuranceAnnualVnd,
      maintenanceAnnualVnd: maintenanceAnnualVnd ?? this.maintenanceAnnualVnd,
      roadFeeAnnualVnd: roadFeeAnnualVnd ?? this.roadFeeAnnualVnd,
      inspectionAnnualVnd: inspectionAnnualVnd ?? this.inspectionAnnualVnd,
      tiresAnnualVnd: tiresAnnualVnd ?? this.tiresAnnualVnd,
      washParkingAnnualVnd: washParkingAnnualVnd ?? this.washParkingAnnualVnd,
      depreciationPercentPerYear:
          depreciationPercentPerYear ?? this.depreciationPercentPerYear,
    );
  }

  Map<String, dynamic> toJson() => {
        'kmPerYear': kmPerYear,
        'fuelPricePerUnit': fuelPricePerUnit,
        'fuelConsumption': fuelConsumption,
        'fuelType': fuelType.storageKey,
        'tndsInsuranceAnnualVnd': tndsInsuranceAnnualVnd,
        'physicalInsuranceAnnualVnd': physicalInsuranceAnnualVnd,
        'maintenanceAnnualVnd': maintenanceAnnualVnd,
        'roadFeeAnnualVnd': roadFeeAnnualVnd,
        'inspectionAnnualVnd': inspectionAnnualVnd,
        'tiresAnnualVnd': tiresAnnualVnd,
        'washParkingAnnualVnd': washParkingAnnualVnd,
        'depreciationPercentPerYear': depreciationPercentPerYear,
      };

  factory OperatingInputs.fromJson(Map<String, dynamic> json) {
    return OperatingInputs(
      kmPerYear: json['kmPerYear'] as int,
      fuelPricePerUnit: (json['fuelPricePerUnit'] as num).toDouble(),
      fuelConsumption: (json['fuelConsumption'] as num).toDouble(),
      fuelType: FuelTypeX.fromString(json['fuelType'] as String? ?? 'gasoline'),
      tndsInsuranceAnnualVnd: json['tndsInsuranceAnnualVnd'] as int? ?? 480700,
      physicalInsuranceAnnualVnd:
          json['physicalInsuranceAnnualVnd'] as int? ?? 0,
      maintenanceAnnualVnd: json['maintenanceAnnualVnd'] as int? ?? 5000000,
      roadFeeAnnualVnd: json['roadFeeAnnualVnd'] as int? ?? 1560000,
      inspectionAnnualVnd: json['inspectionAnnualVnd'] as int? ?? 340000,
      tiresAnnualVnd: json['tiresAnnualVnd'] as int? ?? 0,
      washParkingAnnualVnd: json['washParkingAnnualVnd'] as int? ?? 0,
      depreciationPercentPerYear:
          (json['depreciationPercentPerYear'] as num?)?.toDouble() ?? 10,
    );
  }
}
