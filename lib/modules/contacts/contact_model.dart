class Contact {
  final String id;
  final String name;
  final String phone;
  final String? profilePic;
  final DateTime? createdAt;

  Contact({
    this.id = '',
    required this.name,
    required this.phone,
    this.profilePic,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'profilePic': profilePic ?? '',
      'createdAt': createdAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
    };
  }

  factory Contact.fromMap(String id, Map<String, dynamic> map) {
    return Contact(
      id: id,
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      profilePic: map['profilePic'],
      createdAt: map['createdAt'] != null 
          ? DateTime.parse(map['createdAt'])
          : null,
    );
  }

  Contact copyWith({
    String? id,
    String? name,
    String? phone,
    String? profilePic,
    DateTime? createdAt,
  }) {
    return Contact(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      profilePic: profilePic ?? this.profilePic,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() => 'Contact(id: $id, name: $name, phone: $phone)';
}
