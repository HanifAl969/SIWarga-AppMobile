class CommunityCommentModel {
  final String id;
  final String threadId;
  final String userId;
  String content;
  String createdAt;

  CommunityCommentModel({
    required this.id,
    required this.threadId,
    required this.userId,
    required this.content,
    required this.createdAt,
  });

  Map<String, dynamic> toDb() => {
        'id': id,
        'threadId': threadId,
        'userId': userId,
        'content': content,
        'createdAt': createdAt,
      };

  factory CommunityCommentModel.fromDb(Map<String, dynamic> row) =>
      CommunityCommentModel(
        id: row['id'],
        threadId: row['threadId'],
        userId: row['userId'],
        content: row['content'],
        createdAt: row['createdAt'],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'threadId': threadId,
        'userId': userId,
        'content': content,
        'createdAt': createdAt,
      };

  factory CommunityCommentModel.fromJson(Map<String, dynamic> json) =>
      CommunityCommentModel(
        id: json['id'],
        threadId: json['threadId'],
        userId: json['userId'],
        content: json['content'],
        createdAt: json['createdAt'],
      );
}
