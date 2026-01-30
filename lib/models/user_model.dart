class UserModel {
  final String name;
  final String role;
  final String email;
  final String location;
  final String bio;
  final String? profileImagePath;

  const UserModel({
    required this.name,
    required this.role,
    required this.email,
    required this.location,
    required this.bio,
    this.profileImagePath,
  });
}
