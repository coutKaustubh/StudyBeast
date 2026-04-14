class UserModel {
  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.avatarColor,
    required this.createdAt,
  });

  final int id;
  final String name;
  final String email;
  final String passwordHash;
  final String avatarColor;
  final String createdAt;

  factory UserModel.fromMap(Map<String, Object?> map) {
    return UserModel(
      id: map['id'] as int,
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      passwordHash: map['password_hash'] as String? ?? '',
      avatarColor: map['avatar_color'] as String? ?? '#6C63FF',
      createdAt: map['created_at'] as String? ?? '',
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'email': email,
        'password_hash': passwordHash,
        'avatar_color': avatarColor,
        'created_at': createdAt,
      };
}
