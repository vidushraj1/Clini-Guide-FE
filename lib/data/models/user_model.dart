import 'package:equatable/equatable.dart';

class UserProfileModel extends Equatable {
  final String? name;
  final int? age;
  final String? gender;
  final List<String> allergies;
  final List<String> existingMedications;
  final String? lifestyle;

  const UserProfileModel({
    this.name,
    this.age,
    this.gender,
    this.allergies = const [],
    this.existingMedications = const [],
    this.lifestyle,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const UserProfileModel();

    List<String> parseStringList(dynamic list) {
      if (list is List) {
        return list
            .map((e) => e?.toString().trim())
            .where((s) => s != null && s.isNotEmpty)
            .toList()
            .cast<String>();
      }
      return [];
    }

    return UserProfileModel(
      name: json['name'] as String?,
      age: json['age'] as int?,
      gender: json['gender'] as String?,
      allergies: parseStringList(json['allergies']),
      existingMedications: parseStringList(json['existingMedications']),
      lifestyle: json['lifestyle'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (name != null) 'name': name,
      if (age != null) 'age': age,
      if (gender != null) 'gender': gender,
      'allergies': allergies,
      'existingMedications': existingMedications,
      if (lifestyle != null) 'lifestyle': lifestyle,
    };
  }

  UserProfileModel copyWith({
    String? name,
    int? age,
    String? gender,
    List<String>? allergies,
    List<String>? existingMedications,
    String? lifestyle,
  }) {
    return UserProfileModel(
      name: name ?? this.name,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      allergies: allergies ?? this.allergies,
      existingMedications: existingMedications ?? this.existingMedications,
      lifestyle: lifestyle ?? this.lifestyle,
    );
  }


  @override
  List<Object?> get props => [name, age, gender, allergies, existingMedications, lifestyle];

  @override
  bool get stringify => true;
}

class UserModel extends Equatable {
  final String id;
  final String email;
  final String role;
  final UserProfileModel profile;
  final DateTime? createdAt;

  const UserModel({
    required this.id,
    required this.email,
    required this.role,
    this.profile = const UserProfileModel(),
    this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    DateTime? tryParseDate(String? dateString) {
      if (dateString == null) return null;
      return DateTime.tryParse(dateString);
    }

    return UserModel(
      id: json['_id'] as String? ?? 'error_id_${DateTime.now().millisecondsSinceEpoch}',
      email: json['email'] as String? ?? 'error_email@example.com',
      role: json['role'] as String? ?? 'patient',
      profile: UserProfileModel.fromJson(json['profile'] as Map<String, dynamic>?),
      createdAt: tryParseDate(json['createdAt'] as String?),
    );
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? role,
    UserProfileModel? profile,
    DateTime? createdAt,
    bool? clearCreatedAt = false,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      role: role ?? this.role,
      profile: profile ?? this.profile,
      createdAt: clearCreatedAt == true ? null : (createdAt ?? this.createdAt),
    );
  }

  @override
  List<Object?> get props => [id, email, role, profile, createdAt];

  @override
  bool get stringify => true;
}