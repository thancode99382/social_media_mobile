import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:social_media_mobile/domain/entities/user.dart' as domain;

class UserModel {
  final String uid;
  final String email;
  final String username;
  final String? photoUrl;
  final DateTime? createdAt;

  const UserModel({
    required this.uid,
    required this.email,
    required this.username,
    this.photoUrl,
    this.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, {required String uid}) {
    final ts = map['createdAt'];
    DateTime? createdAt;
    if (ts is Timestamp) createdAt = ts.toDate();
    if (ts is int) createdAt = DateTime.fromMillisecondsSinceEpoch(ts);
    return UserModel(
      uid: uid,
      email: map['email'] ?? '',
      username: map['username'] ?? '',
      photoUrl: map['photoUrl'] as String?,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'username': username,
      if (photoUrl != null) 'photoUrl': photoUrl,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };
  }

  domain.User toEntity() => domain.User(
        uid: uid,
        email: email,
        username: username,
        photoUrl: photoUrl,
        createdAt: createdAt,
      );

  static UserModel fromEntity(domain.User user) => UserModel(
        uid: user.uid,
        email: user.email,
        username: user.username,
        photoUrl: user.photoUrl,
        createdAt: user.createdAt,
      );
}
