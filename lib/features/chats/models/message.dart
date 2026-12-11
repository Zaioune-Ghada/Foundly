class Message {
  final String id;
  final String text;
  final DateTime timestamp;
  final bool isMine;
  final bool isSystem;
  final String photoPath;

  const Message({
    required this.id,
    required this.text,
    required this.timestamp,
    required this.isMine,
    this.isSystem = false,
    this.photoPath = '',
  });

  bool get isImage => photoPath.isNotEmpty;
}
