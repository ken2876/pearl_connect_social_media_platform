class UserModel {
  final String uid;
  final String name;
  final String phone;
  final String profilePic;

  UserModel({required this.uid, required this.name, required this.phone, required this.profilePic});

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'],
      name: map['name'],
      phone: map['phone'],
      profilePic: map['profilePic'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'phone': phone,
      'profilePic': profilePic,
    };
  }
}
