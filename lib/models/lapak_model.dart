import 'dart:convert';

class LapakModel {
  final String id;
  final String userId;
  final String userName;
  final String businessName;
  final String ownerName;
  final String description;
  final String phone;
  final String category;
  final String openHours;
  final String address;
  final List<String> imagePaths;
  final String createdAt;

  LapakModel({
    required this.id,
    this.userId = '',
    this.userName = '',
    required this.businessName,
    required this.ownerName,
    required this.description,
    required this.phone,
    required this.category,
    required this.openHours,
    required this.address,
    this.imagePaths = const [],
    required this.createdAt,
  });

  Map<String, dynamic> toDb() => {
        'id': id,
        'userId': userId,
        'userName': userName,
        'businessName': businessName,
        'ownerName': ownerName,
        'description': description,
        'phone': phone,
        'category': category,
        'openHours': openHours,
        'address': address,
        'imagePaths': jsonEncode(imagePaths),
        'createdAt': createdAt,
      };

  factory LapakModel.fromDb(Map<String, dynamic> row) => LapakModel(
        id: row['id'],
        userId: row['userId'] ?? '',
        userName: row['userName'] ?? '',
        businessName: row['businessName'],
        ownerName: row['ownerName'],
        description: row['description'],
        phone: row['phone'],
        category: row['category'],
        openHours: row['openHours'],
        address: row['address'],
        imagePaths: row['imagePaths'] != null
            ? List<String>.from(jsonDecode(row['imagePaths']))
            : [],
        createdAt: row['createdAt'],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'userName': userName,
        'businessName': businessName,
        'ownerName': ownerName,
        'description': description,
        'phone': phone,
        'category': category,
        'openHours': openHours,
        'address': address,
        'imagePaths': imagePaths,
        'createdAt': createdAt,
      };

  factory LapakModel.fromJson(Map<String, dynamic> json) => LapakModel(
        id: json['id'],
        userId: json['userId'] ?? '',
        userName: json['userName'] ?? '',
        businessName: json['businessName'],
        ownerName: json['ownerName'],
        description: json['description'],
        phone: json['phone'],
        category: json['category'],
        openHours: json['openHours'],
        address: json['address'],
        imagePaths: List<String>.from(json['imagePaths'] ?? []),
        createdAt: json['createdAt'],
      );
}
