class CharityModel {
  final int id;
  final int userId;
  final String name;
  final String email;
  final String? phone;
  final String licenseNumber;
  final String? description;
  final DateTime? createdAt;

  CharityModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.email,
    this.phone,
    required this.licenseNumber,
    this.description,
    this.createdAt,
  });

  factory CharityModel.fromJson(Map<String, dynamic> json) {
    return CharityModel(
      id: json['id'] ?? 0,
      userId: json['userId'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      licenseNumber: json['licenseNumber'] ?? '',
      description: json['description'],
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'email': email,
      'phone': phone,
      'licenseNumber': licenseNumber,
      'description': description,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}
