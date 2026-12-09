import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String id;
  final String name;
  final String username;
  final String email;
  final int xp;
  final String? photoPath;
  final DateTime? createdAt;

  const AppUser({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    this.xp = 0,
    this.photoPath,
    this.createdAt,
  });

  factory AppUser.fromMap(String id, Map<String, dynamic> data) {
    final photo = ((data['photoPath'] ?? data['photoUrl']) as String?)?.trim();
    return AppUser(
      id: id,
      name: (data['name'] ?? '') as String,
      username: (data['username'] ?? '') as String,
      email: (data['email'] ?? '') as String,
      xp: (data['xp'] ?? 0) as int,
      photoPath: (photo == null || photo.isEmpty) ? null : photo,
      createdAt: data['createdAt'] is Timestamp
          ? (data['createdAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'username': username,
      'email': email,
      'xp': xp,
      if (photoPath != null) 'photoPath': photoPath,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };
  }

  AppUser copyWith({
    String? name,
    String? username,
    int? xp,
    String? photoPath,
  }) {
    return AppUser(
      id: id,
      name: name ?? this.name,
      username: username ?? this.username,
      email: email,
      xp: xp ?? this.xp,
      photoPath: photoPath ?? this.photoPath,
      createdAt: createdAt,
    );
  }
}
