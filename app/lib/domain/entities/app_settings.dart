class AppSettings {
  const AppSettings({
    this.defaultKmPerYear = 15000,
    this.fuelPriceGasoline = 23500,
    this.fuelPriceDiesel = 21000,
    this.fuelPriceElectric = 3200,
    this.registrationFeePreset = 2000000,
    this.registrationTaxPercent = 2,
    this.themeMode = 'system',
  });

  final int defaultKmPerYear;
  final double fuelPriceGasoline;
  final double fuelPriceDiesel;
  final double fuelPriceElectric;
  final int registrationFeePreset;
  final double registrationTaxPercent;
  final String themeMode;

  AppSettings copyWith({
    int? defaultKmPerYear,
    double? fuelPriceGasoline,
    double? fuelPriceDiesel,
    double? fuelPriceElectric,
    int? registrationFeePreset,
    double? registrationTaxPercent,
    String? themeMode,
  }) {
    return AppSettings(
      defaultKmPerYear: defaultKmPerYear ?? this.defaultKmPerYear,
      fuelPriceGasoline: fuelPriceGasoline ?? this.fuelPriceGasoline,
      fuelPriceDiesel: fuelPriceDiesel ?? this.fuelPriceDiesel,
      fuelPriceElectric: fuelPriceElectric ?? this.fuelPriceElectric,
      registrationFeePreset:
          registrationFeePreset ?? this.registrationFeePreset,
      registrationTaxPercent:
          registrationTaxPercent ?? this.registrationTaxPercent,
      themeMode: themeMode ?? this.themeMode,
    );
  }

  Map<String, dynamic> toJson() => {
        'defaultKmPerYear': defaultKmPerYear,
        'fuelPriceGasoline': fuelPriceGasoline,
        'fuelPriceDiesel': fuelPriceDiesel,
        'fuelPriceElectric': fuelPriceElectric,
        'registrationFeePreset': registrationFeePreset,
        'registrationTaxPercent': registrationTaxPercent,
        'themeMode': themeMode,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      defaultKmPerYear: json['defaultKmPerYear'] as int? ?? 15000,
      fuelPriceGasoline:
          (json['fuelPriceGasoline'] as num?)?.toDouble() ?? 23500,
      fuelPriceDiesel: (json['fuelPriceDiesel'] as num?)?.toDouble() ?? 21000,
      fuelPriceElectric:
          (json['fuelPriceElectric'] as num?)?.toDouble() ?? 3200,
      registrationFeePreset: json['registrationFeePreset'] as int? ?? 2000000,
      registrationTaxPercent:
          (json['registrationTaxPercent'] as num?)?.toDouble() ?? 2,
      themeMode: json['themeMode'] as String? ?? 'system',
    );
  }
}
