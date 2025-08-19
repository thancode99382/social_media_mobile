class User {
  final String uid;
  final String email;
  final String username;

  final String? photoUrl;
  final DateTime? createdAt;

  const User({
    required this.uid,
    required this.email,
    required this.username,
    this.photoUrl,
    this.createdAt,
  });

  User copyWith({
    String? uid,
    String? email,
    String? username,
    String? photoUrl,
    DateTime? createdAt,
  }) =>
      User(
        uid: uid ?? this.uid,
        email: email ?? this.email,
        username: username ?? this.username,
        photoUrl: photoUrl ?? this.photoUrl,
        createdAt: createdAt ?? this.createdAt,
      );
}
