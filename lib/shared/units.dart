/// Preferred measurement system. Values are always stored canonically:
/// kilograms, centimetres, mg/dL (glucose) and mmol/L (ketones).
enum UnitSystem { europe, uk, us }

extension UnitSystemInfo on UnitSystem {
  String get key => name;

  bool get usesPounds => this != UnitSystem.europe;
  bool get usesInches => this != UnitSystem.europe;
  bool get usesMgDlGlucose => this != UnitSystem.uk;
  bool get usesMgDlKetones => this == UnitSystem.us;

  String get weightUnit => usesPounds ? 'lb' : 'kg';
  String get lengthUnit => usesInches ? 'in' : 'cm';
  String get glucoseUnit => usesMgDlGlucose ? 'mg/dL' : 'mmol/L';
  String get ketonesUnit => usesMgDlKetones ? 'mg/dL' : 'mmol/L';

  static UnitSystem fromKey(String? key) => UnitSystem.values.firstWhere(
    (value) => value.name == key,
    orElse: () => UnitSystem.europe,
  );
}

class MeasurementUnits {
  const MeasurementUnits(this.system);

  final UnitSystem system;

  bool get usesPounds => system.usesPounds;
  bool get usesInches => system.usesInches;
  String get weightUnit => system.weightUnit;
  String get lengthUnit => system.lengthUnit;
  String get glucoseUnit => system.glucoseUnit;
  String get ketonesUnit => system.ketonesUnit;
  String get summary =>
      '${system.weightUnit} · ${system.lengthUnit} · ${system.glucoseUnit}';

  double weightFromKg(double kg) => Units.kgToLb(kg);
  double weightToKg(double value) => Units.lbToKg(value);
  double lengthFromCm(double cm) => Units.cmToInches(cm);
  double lengthToCm(double value) => Units.inchesToCm(value);
  double glucoseFromMgDl(double value) => Units.glucoseMgDlToMmol(value);
  double glucoseToMgDl(double value) => Units.glucoseMmolToMgDl(value);
  double ketonesFromMmol(double value) => Units.ketonesMmolToMgDl(value);
  double ketonesToMmol(double value) => Units.ketonesMgDlToMmol(value);

  String formatWeight(double kg) => Units.formatWeight(kg, system);
  String formatLength(double cm) => Units.formatLength(cm, system);
  String formatGlucose(double mgDl) => Units.formatGlucose(mgDl, system);
  String formatKetones(double mmol) => Units.formatKetones(mmol, system);

  double get weightMin => usesPounds ? 2 : 1;
  double get weightMax => usesPounds ? 440 : 200;
  double get lengthMin => usesInches ? 8 : 20;
  double get lengthMax => usesInches ? 118 : 300;
  double get glucoseMin => 0;
  double get glucoseMax => system.usesMgDlGlucose ? 2412 : 134;
  double get ketonesMin => 0;
  double get ketonesMax => system.usesMgDlKetones ? 312 : 30;
}

class Units {
  Units._();

  static const kgPerLb = 0.45359237;
  static const cmPerInch = 2.54;
  static const glucoseMgDlPerMmol = 18.0182;
  static const ketonesMgDlPerMmol = 10.4;

  static double kgToLb(double kg) => kg / kgPerLb;
  static double lbToKg(double lb) => lb * kgPerLb;
  static double cmToInches(double cm) => cm / cmPerInch;
  static double inchesToCm(double inches) => inches * cmPerInch;

  static double glucoseMgDlToMmol(double mgDl) => mgDl / glucoseMgDlPerMmol;
  static double glucoseMmolToMgDl(double mmol) => mmol * glucoseMgDlPerMmol;
  static double ketonesMmolToMgDl(double mmol) => mmol * ketonesMgDlPerMmol;
  static double ketonesMgDlToMmol(double mgDl) => mgDl / ketonesMgDlPerMmol;

  static double weightFromKg(double value, UnitSystem system) =>
      system.usesPounds ? kgToLb(value) : value;

  static double weightToKg(double value, UnitSystem system) =>
      system.usesPounds ? lbToKg(value) : value;

  static double lengthFromCm(double value, UnitSystem system) =>
      system.usesInches ? cmToInches(value) : value;

  static double lengthToCm(double value, UnitSystem system) =>
      system.usesInches ? inchesToCm(value) : value;

  static double glucoseFromMgDl(double value, UnitSystem system) =>
      system.usesMgDlGlucose ? value : glucoseMgDlToMmol(value);

  static double glucoseToMgDl(double value, UnitSystem system) =>
      system.usesMgDlGlucose ? value : glucoseMmolToMgDl(value);

  static double ketonesFromMmol(double value, UnitSystem system) =>
      system.usesMgDlKetones ? ketonesMmolToMgDl(value) : value;

  static double ketonesToMmol(double value, UnitSystem system) =>
      system.usesMgDlKetones ? ketonesMgDlToMmol(value) : value;

  static String formatWeight(double kg, UnitSystem system) {
    final value = weightFromKg(kg, system);
    return '${value.toStringAsFixed(1)} ${system.weightUnit}';
  }

  static String formatLength(double cm, UnitSystem system) {
    final value = lengthFromCm(cm, system);
    return '${value.toStringAsFixed(1)} ${system.lengthUnit}';
  }

  static String formatGlucose(double mgDl, UnitSystem system) {
    if (system.usesMgDlGlucose) {
      return '${mgDl.toStringAsFixed(0)} ${system.glucoseUnit}';
    }
    final value = glucoseMgDlToMmol(mgDl);
    return '${value.toStringAsFixed(1)} ${system.glucoseUnit}';
  }

  static String formatKetones(double mmol, UnitSystem system) {
    if (system.usesMgDlKetones) {
      final value = ketonesMmolToMgDl(mmol);
      return '${value.toStringAsFixed(0)} ${system.ketonesUnit}';
    }
    return '${mmol.toStringAsFixed(2)} ${system.ketonesUnit}';
  }
}
