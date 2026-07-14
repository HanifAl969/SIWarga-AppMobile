class IuranModel {
  final String id;
  final String userId;
  final String month;
  final int year;
  int amount;
  bool isPaid;
  int? paidAmount;
  String? paidDate;
  String nama;

  IuranModel({
    required this.id,
    required this.userId,
    required this.month,
    required this.year,
    required this.amount,
    this.isPaid = false,
    this.paidAmount,
    this.paidDate,
    this.nama = 'Iuran Bulanan',
  });

  String get monthName {
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    return months[int.parse(month) - 1];
  }

  Map<String, dynamic> toDb() => {
        'id': id,
        'userId': userId,
        'month': month,
        'year': year,
        'amount': amount,
        'isPaid': isPaid ? 1 : 0,
        'paidAmount': paidAmount,
        'paidDate': paidDate,
        'nama': nama,
      };

  factory IuranModel.fromDb(Map<String, dynamic> row) => IuranModel(
        id: row['id'],
        userId: row['userId'],
        month: row['month'],
        year: row['year'],
        amount: row['amount'],
        isPaid: row['isPaid'] == 1 || row['isPaid'] == true,
        paidAmount: row['paidAmount'],
        paidDate: row['paidDate'],
        nama: row['nama'] ?? 'Iuran Bulanan',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'month': month,
        'year': year,
        'amount': amount,
        'isPaid': isPaid,
        'paidAmount': paidAmount,
        'paidDate': paidDate,
        'nama': nama,
      };

  factory IuranModel.fromJson(Map<String, dynamic> json) => IuranModel(
        id: json['id'],
        userId: json['userId'],
        month: json['month'],
        year: json['year'],
        amount: json['amount'],
        isPaid: json['isPaid'] == true,
        paidAmount: json['paidAmount'],
        paidDate: json['paidDate'],
        nama: json['nama'] ?? 'Iuran Bulanan',
      );
}
