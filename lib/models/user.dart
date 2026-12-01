enum UserRole { mahasiswa, penjual }

/// Tanpa login: akun hanya simulasi dan tidak disimpan ke Hive.
class User {
  final String id;
  final String name;
  final String email;
  final UserRole role;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });
}
