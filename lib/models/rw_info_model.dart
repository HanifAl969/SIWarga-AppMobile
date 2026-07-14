class RwInfoModel {
  final String rt;
  final String rw;
  final String ketuaRT;
  final String ketuaRW;
  final int totalWarga;
  final int totalKK;
  final String alamatKantor;
  final String kontak;
  final String? ketuaRTPhoto;
  final String? ketuaRWPhoto;

  RwInfoModel({
    this.rt = 'RT 03',
    this.rw = 'RW 07',
    this.ketuaRT = 'Slamet',
    this.ketuaRW = 'Hartono',
    this.totalWarga = 120,
    this.totalKK = 35,
    this.alamatKantor = 'Jl. Merdeka No. 1',
    this.kontak = '0812-3456-7890',
    this.ketuaRTPhoto,
    this.ketuaRWPhoto,
  });

  Map<String, dynamic> toJson() => {
        'rt': rt,
        'rw': rw,
        'ketuaRT': ketuaRT,
        'ketuaRW': ketuaRW,
        'totalWarga': totalWarga,
        'totalKK': totalKK,
        'alamatKantor': alamatKantor,
        'kontak': kontak,
        'ketuaRTPhoto': ketuaRTPhoto,
        'ketuaRWPhoto': ketuaRWPhoto,
      };

  factory RwInfoModel.fromJson(Map<String, dynamic> json) => RwInfoModel(
        rt: json['rt'] ?? 'RT 03',
        rw: json['rw'] ?? 'RW 07',
        ketuaRT: json['ketuaRT'] ?? 'Slamet',
        ketuaRW: json['ketuaRW'] ?? 'Hartono',
        totalWarga: json['totalWarga'] ?? 120,
        totalKK: json['totalKK'] ?? 35,
        alamatKantor: json['alamatKantor'] ?? 'Jl. Merdeka No. 1',
        kontak: json['kontak'] ?? '0812-3456-7890',
        ketuaRTPhoto: json['ketuaRTPhoto'],
        ketuaRWPhoto: json['ketuaRWPhoto'],
      );

  Map<String, dynamic> toDb() => {
        'id': 1,
        'rt': rt,
        'rw': rw,
        'ketuaRT': ketuaRT,
        'ketuaRW': ketuaRW,
        'totalWarga': totalWarga,
        'totalKK': totalKK,
        'alamatKantor': alamatKantor,
        'kontak': kontak,
        'ketuaRTPhoto': ketuaRTPhoto,
        'ketuaRWPhoto': ketuaRWPhoto,
      };

  factory RwInfoModel.fromDb(Map<String, dynamic> row) => RwInfoModel(
        rt: row['rt'] ?? 'RT 03',
        rw: row['rw'] ?? 'RW 07',
        ketuaRT: row['ketuaRT'] ?? 'Slamet',
        ketuaRW: row['ketuaRW'] ?? 'Hartono',
        totalWarga: row['totalWarga'] ?? 120,
        totalKK: row['totalKK'] ?? 35,
        alamatKantor: row['alamatKantor'] ?? 'Jl. Merdeka No. 1',
        kontak: row['kontak'] ?? '0812-3456-7890',
        ketuaRTPhoto: row['ketuaRTPhoto'],
        ketuaRWPhoto: row['ketuaRWPhoto'],
      );

  RwInfoModel copyWith({
    String? rt,
    String? rw,
    String? ketuaRT,
    String? ketuaRW,
    int? totalWarga,
    int? totalKK,
    String? alamatKantor,
    String? kontak,
    String? ketuaRTPhoto,
    String? ketuaRWPhoto,
  }) =>
      RwInfoModel(
        rt: rt ?? this.rt,
        rw: rw ?? this.rw,
        ketuaRT: ketuaRT ?? this.ketuaRT,
        ketuaRW: ketuaRW ?? this.ketuaRW,
        totalWarga: totalWarga ?? this.totalWarga,
        totalKK: totalKK ?? this.totalKK,
        alamatKantor: alamatKantor ?? this.alamatKantor,
        kontak: kontak ?? this.kontak,
        ketuaRTPhoto: ketuaRTPhoto ?? this.ketuaRTPhoto,
        ketuaRWPhoto: ketuaRWPhoto ?? this.ketuaRWPhoto,
      );
}
