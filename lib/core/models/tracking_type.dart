enum TrackingType { standard, plateBased, bodyweight, timeDistance }

extension TrackingTypeExtension on TrackingType {
  String get value => name;

  static TrackingType fromString(String s) =>
      TrackingType.values.firstWhere((e) => e.name == s);
}
