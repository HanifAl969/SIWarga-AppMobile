class ComplaintModel {
  String id;
  String userId;
  String title;
  String description;
  String status;
  String date;
  String? imagePath;

  ComplaintModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    this.status = 'Menunggu',
    required this.date,
    this.imagePath,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'title': title,
        'description': description,
        'status': status,
        'date': date,
        'imagePath': imagePath,
      };

  factory ComplaintModel.fromJson(Map<String, dynamic> json) =>
      ComplaintModel(
        id: json['id'],
        userId: json['userId'] ?? '',
        title: json['title'],
        description: json['description'],
        status: json['status'] ?? 'Menunggu',
        date: json['date'],
        imagePath: json['imagePath'],
      );

  Map<String, dynamic> toDb() => {
        'id': id,
        'userId': userId,
        'title': title,
        'description': description,
        'status': status,
        'date': date,
        'imagePath': imagePath,
      };

  factory ComplaintModel.fromDb(Map<String, dynamic> row) =>
      ComplaintModel(
        id: row['id'],
        userId: row['userId'] ?? '',
        title: row['title'],
        description: row['description'],
        status: row['status'] ?? 'Menunggu',
        date: row['date'],
        imagePath: row['imagePath'],
      );
}
