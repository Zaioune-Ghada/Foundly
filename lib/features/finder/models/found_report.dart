
class FoundReport {
  final String tagId;
  final String? location;
  final String message;
  final DateTime createdAt;

  FoundReport({
    required this.tagId,
    this.location,
    required this.message,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}
