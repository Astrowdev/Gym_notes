enum InputUnit { kg, lbs }

extension InputUnitExtension on InputUnit {
  static const double kLbsPerKg = 2.20462262;
  
  double toKg(double value) =>
      this == InputUnit.lbs ? value / kLbsPerKg : value;
      
  double fromKg(double value) =>
      this == InputUnit.lbs ? value * kLbsPerKg : value;
      
  String get label => this == InputUnit.kg ? 'KG' : 'LBS';
}
