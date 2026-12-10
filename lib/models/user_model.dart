class UserModel {
  final int? id;
  final String nama;
  final String email;
  final String passwordHash;
  final String? createdAt;

  UserModel({
    this.id,
    required this.nama,
    required this.email,
    required this.passwordHash,
    this.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
        id: map['id'] as int?,
        nama: map['nama'] as String,
        email: map['email'] as String,
        passwordHash: map['password_hash'] as String,
        createdAt: map['created_at'] as String?,
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'nama': nama,
        'email': email,
        'password_hash': passwordHash,
      };
}