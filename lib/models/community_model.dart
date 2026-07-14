class CommunityModel {
  final String id;
  String name;
  String description;
  String? photoPath;
  String? schedule;
  String ketuaId;
  String createdAt;
  String status;
  int memberCount;

  CommunityModel({
    required this.id,
    required this.name,
    this.description = '',
    this.photoPath,
    this.schedule,
    required this.ketuaId,
    required this.createdAt,
    this.status = 'active',
    this.memberCount = 0,
  });

  Map<String, dynamic> toDb() => {
        'id': id,
        'name': name,
        'description': description,
        'photoPath': photoPath,
        'schedule': schedule,
        'ketuaId': ketuaId,
        'createdAt': createdAt,
        'status': status,
      };

  factory CommunityModel.fromDb(Map<String, dynamic> row) => CommunityModel(
        id: row['id'],
        name: row['name'],
        description: row['description'] ?? '',
        photoPath: row['photoPath'],
        schedule: row['schedule'],
        ketuaId: row['ketuaId'],
        createdAt: row['createdAt'],
        status: row['status'] ?? 'active',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'photoPath': photoPath,
        'schedule': schedule,
        'ketuaId': ketuaId,
        'createdAt': createdAt,
        'status': status,
      };

  factory CommunityModel.fromJson(Map<String, dynamic> json) =>
      CommunityModel(
        id: json['id'],
        name: json['name'],
        description: json['description'] ?? '',
        photoPath: json['photoPath'],
        schedule: json['schedule'],
        ketuaId: json['ketuaId'],
        createdAt: json['createdAt'],
        status: json['status'] ?? 'active',
      );
}
