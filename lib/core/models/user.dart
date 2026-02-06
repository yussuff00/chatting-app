class UserModel {
  final String uid;
  final String name;
  final String email;
  final String username;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.username,
  });

  factory UserModel.fromMap(String uid, Map<String, dynamic> data) {
    return UserModel(
      uid: uid,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      username: data['username'] ?? '',
    );
  }
}
