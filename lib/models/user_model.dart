import '../constants/app_constants.dart';

class UserModel {
  final String id;
  String name;
  String house;
  String blok;
  String ktp;
  String kk;
  String password;
  UserRole role;
  UserStatus status;
  String? profilePhoto;
  String? housePhoto;
  final String createdAt;

  UserModel({
    required this.id,
    required this.name,
    required this.house,
    this.blok = 'A',
    this.ktp = '',
    this.kk = '',
    required this.password,
    this.role = UserRole.warga,
    this.status = UserStatus.pending,
    this.profilePhoto,
    this.housePhoto,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'house': house,
        'blok': blok,
        'ktp': ktp,
        'kk': kk,
        'password': password,
        'role': role.value,
        'status': status.value,
        'profilePhoto': profilePhoto,
        'housePhoto': housePhoto,
        'createdAt': createdAt,
      };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'],
        name: json['name'],
        house: json['house'],
        blok: json['blok'] ?? 'A',
        ktp: json['ktp'] ?? '',
        kk: json['kk'] ?? '',
        password: json['password'],
        role: UserRole.fromString(json['role'] ?? 'warga'),
        status: UserStatus.fromString(json['status'] ?? 'pending'),
        profilePhoto: json['profilePhoto'],
        housePhoto: json['housePhoto'],
        createdAt: json['createdAt'],
      );

  Map<String, dynamic> toDb() => {
        'id': id,
        'name': name,
        'house': house,
        'blok': blok,
        'ktp': ktp,
        'kk': kk,
        'password': password,
        'role': role.value,
        'status': status.value,
        'profilePhoto': profilePhoto,
        'housePhoto': housePhoto,
        'createdAt': createdAt,
      };

  factory UserModel.fromDb(Map<String, dynamic> row) => UserModel(
        id: row['id'],
        name: row['name'],
        house: row['house'],
        blok: row['blok'] ?? 'A',
        ktp: row['ktp'] ?? '',
        kk: row['kk'] ?? '',
        password: row['password'],
        role: UserRole.fromString(row['role'] ?? 'warga'),
        status: UserStatus.fromString(row['status'] ?? 'pending'),
        profilePhoto: row['profilePhoto'],
        housePhoto: row['housePhoto'],
        createdAt: row['createdAt'],
      );
}
