class AnnouncementModel {
  final String id;
  final String title;
  final String body;
  final String date;
  final String author;

  AnnouncementModel({
    required this.id,
    required this.title,
    required this.body,
    required this.date,
    required this.author,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'date': date,
        'author': author,
      };

  factory AnnouncementModel.fromJson(Map<String, dynamic> json) =>
      AnnouncementModel(
        id: json['id'],
        title: json['title'],
        body: json['body'],
        date: json['date'],
        author: json['author'],
      );
}
