class UserModel {
  final int id;
  final String username;
  final String? fullName;
  final String email;
  final String role;

  UserModel({
    required this.id,
    required this.username,
    this.fullName,
    required this.email,
    required this.role,
  });

  String get name =>
      (fullName != null && fullName!.trim().isNotEmpty) ? fullName! : username;

  factory UserModel.fromJson(Map<String, dynamic> json, {required String role}) {
    return UserModel(
      id: json['id'] as int,
      username: json['username'] ?? '',
      fullName: json['full_name'],
      email: json['email'] ?? '',
      role: role,
    );
  }
}