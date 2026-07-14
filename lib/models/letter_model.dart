class LetterModel {
  final String id;
  final String userId;
  String userName;
  String letterType;
  String reason;
  String status;
  String date;
  String? adminNote;
  String? filePath;

  LetterModel({
    required this.id,
    required this.userId,
    this.userName = '',
    required this.letterType,
    this.reason = '',
    this.status = 'menunggu',
    required this.date,
    this.adminNote,
    this.filePath,
  });

  Map<String, dynamic> toDb() => {
        'id': id,
        'userId': userId,
        'userName': userName,
        'letterType': letterType,
        'reason': reason,
        'status': status,
        'date': date,
        'adminNote': adminNote,
        'filePath': filePath,
      };

  factory LetterModel.fromDb(Map<String, dynamic> row) => LetterModel(
        id: row['id'],
        userId: row['userId'],
        userName: row['userName'] ?? '',
        letterType: row['letterType'],
        reason: row['reason'] ?? '',
        status: row['status'] ?? 'menunggu',
        date: row['date'],
        adminNote: row['adminNote'],
        filePath: row['filePath'],
      );

  Map<String, dynamic> toJson() => toDb();

  factory LetterModel.fromJson(Map<String, dynamic> json) =>
      LetterModel.fromDb(json);
}

const List<String> letterTypes = [
  'Surat Pengantar Domisili',
  'Surat Pengantar Pembuatan/Perubahan KK',
  'Surat Pengantar Pembuatan KTP',
  'Surat Pengantar SKCK',
  'Surat Keterangan Usaha (UMKM)',
  'Surat Keterangan Tidak Mampu',
  'Surat Pengantar Pindah/Datang',
  'Surat Keterangan Kematian',
];
