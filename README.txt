=== SiWarga — Aplikasi Manajemen RW ===

=== 1. Prasyarat ===
- Flutter SDK (minimal versi 3.33+)
- Android Studio / VS Code (opsional)
- Java 17+ (untuk build Android)

=== 2. Setup ===
1. Buka terminal di folder proyek ini
2. Jalankan:
   > flutter pub get

=== 3. Menjalankan (Debug) ===
> flutter run

  - Hot reload: tekan "r" di terminal
  - Hot restart: tekan "R" di terminal

=== 4. Build APK Rilis ===
> flutter build apk --release

  - Output: build\app\outputs\flutter-apk\app-release.apk
  - Ukuran: ~58MB
  - Waktu build: 5-15 menit

=== 5. Login Default ===
  - Superadmin: superadmin / admin123

=== 6. Catatan Penting ===
- Jika build gagal karena spasi di path proyek:
  Hapus folder C:\Users\<user>\.kotlin\ lalu flutter clean
- Untuk menjalankan analisis kode:
  > flutter analyze

=== 7. Struktur Proyek ===
  lib/
    main.dart              — Entry point + provider setup
    database/              — SQLite (sqflite), DatabaseHelper
    models/                — 12 model (user, iuran, lapak, dll)
    providers/             — State management (Provider)
    screens/               — Halaman UI
    widgets/               — Widget reusable
    utils/                 — Helper (page transitions, status)
    constants/             — Enum & konstanta
