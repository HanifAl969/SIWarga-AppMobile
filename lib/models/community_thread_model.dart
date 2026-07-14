class CommunityThreadModel {
  final String id;
  final String communityId;
  final String userId;
  String title;
  String content;
  String createdAt;
  int commentCount;

  CommunityThreadModel({
    required this.id,
    required this.communityId,
    required this.userId,
    required this.title,
    required this.content,
    required this.createdAt,
    this.commentCount = 0,
  });

  Map<String, dynamic> toDb() => {
        'id': id,
        'communityId': communityId,
        'userId': userId,
        'title': title,
        'content': content,
        'createdAt': createdAt,
      };

  factory CommunityThreadModel.fromDb(Map<String, dynamic> row) =>
      CommunityThreadModel(
        id: row['id'],
        communityId: row['communityId'],
        userId: row['userId'],
        title: row['title'],
        content: row['content'],
        createdAt: row['createdAt'],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'communityId': communityId,
        'userId': userId,
        'title': title,
        'content': content,
        'createdAt': createdAt,
      };

  factory CommunityThreadModel.fromJson(Map<String, dynamic> json) =>
      CommunityThreadModel(
        id: json['id'],
        communityId: json['communityId'],
        userId: json['userId'],
        title: json['title'],
        content: json['content'],
        createdAt: json['createdAt'],
      );
}
