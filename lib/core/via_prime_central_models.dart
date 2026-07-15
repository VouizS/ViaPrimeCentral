class FleetMetric {
  const FleetMetric({
    required this.label,
    required this.value,
    required this.description,
  });

  final String label;
  final String value;
  final String description;
}

class CentralActionData {
  const CentralActionData({
    required this.iconCodePoint,
    required this.label,
  });

  final int iconCodePoint;
  final String label;
}
