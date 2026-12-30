class UserModel {
  final String name;
  final String email;
  final String phone;
  final String bloodGroup;

  UserModel({
    required this.name,
    required this.email,
    required this.phone,
    required this.bloodGroup,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'bloodGroup': bloodGroup,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      bloodGroup: map['bloodGroup'] ?? '',
    );
  }
}