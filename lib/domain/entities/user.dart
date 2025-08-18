class User {
  final String uid;
  final String email;
  final String username;
  final String bio;
  final String? photoUrl;
  final DateTime? createdAt;

  const User({
    required this.uid,
    required this.email,
    required this.username,
    required this.bio,
    this.photoUrl,
    this.createdAt,
  });

  User copyWith({
    String? uid,
    String? email,
    String? username,
    String? bio,
    String? photoUrl,
    DateTime? createdAt,
  }) =>
      User(
        uid: uid ?? this.uid,
        email: email ?? this.email,
        username: username ?? this.username,
        bio: bio ?? this.bio,
        photoUrl: photoUrl ?? this.photoUrl,
        createdAt: createdAt ?? this.createdAt,
      );
}
