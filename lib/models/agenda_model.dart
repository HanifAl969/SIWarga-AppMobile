class AgendaModel {
  final String id;
  String title;
  String description;
  String date;
  String time;
  String location;

  AgendaModel({
    required this.id,
    required this.title,
    this.description = '',
    required this.date,
    this.time = '',
    this.location = '',
  });

  Map<String, dynamic> toDb() => {
        'id': id,
        'title': title,
        'description': description,
        'date': date,
        'time': time,
        'location': location,
      };

  factory AgendaModel.fromDb(Map<String, dynamic> row) => AgendaModel(
        id: row['id'],
        title: row['title'],
        description: row['description'] ?? '',
        date: row['date'],
        time: row['time'] ?? '',
        location: row['location'] ?? '',
      );

  Map<String, dynamic> toJson() => toDb();

  factory AgendaModel.fromJson(Map<String, dynamic> json) =>
      AgendaModel.fromDb(json);
}
