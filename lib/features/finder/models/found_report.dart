class FoundReport {
  final String tagId;
  final String? location;
  final double? latitude;
  final double? longitude;
  final double? accuracy;
  final String message;
  final DateTime createdAt;

  FoundReport({
    required this.tagId,
    this.location,
    this.latitude,
    this.longitude,
    this.accuracy,
    required this.message,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  bool get hasCoordinates =>
      latitude != null && longitude != null;
}
