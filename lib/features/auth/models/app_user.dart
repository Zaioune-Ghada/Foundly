import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String id;
  final String name;
  final String username;
  final String email;
  final int xp;
  final DateTime? createdAt;

  const AppUser({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    this.xp = 0,
    this.createdAt,
  });

  factory AppUser.fromMap(String id, Map<String, dynamic> data) {
    return AppUser(
      id: id,
      name: (data['name'] ?? '') as String,
      username: (data['username'] ?? '') as String,
      email: (data['email'] ?? '') as String,
      xp: (data['xp'] ?? 0) as int,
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
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };
  }

  AppUser copyWith({
    String? name,
    String? username,
    int? xp,
  }) {
    return AppUser(
      id: id,
      name: name ?? this.name,
      username: username ?? this.username,
      email: email,
      xp: xp ?? this.xp,
      createdAt: createdAt,
    );
  }
}
