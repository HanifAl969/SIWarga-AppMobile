class LapakItemModel {
  final String id;
  final String lapakId;
  String name;
  int price;
  String description;
  String? imagePath;

  LapakItemModel({
    required this.id,
    required this.lapakId,
    required this.name,
    required this.price,
    this.description = '',
    this.imagePath,
  });

  Map<String, dynamic> toDb() => {
        'id': id,
        'lapakId': lapakId,
        'name': name,
        'price': price,
        'description': description,
        'imagePath': imagePath,
      };

  factory LapakItemModel.fromDb(Map<String, dynamic> row) => LapakItemModel(
        id: row['id'],
        lapakId: row['lapakId'],
        name: row['name'],
        price: row['price'],
        description: row['description'] ?? '',
        imagePath: row['imagePath'],
      );
}
