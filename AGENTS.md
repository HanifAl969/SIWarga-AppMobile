# SiWarga — Agent Guide

## Commands
```sh
flutter analyze          # lint + typecheck (must pass before run)
flutter run              # launch on device/emulator
flutter build apk --release   # Android APK (~58MB, can take 5-15 min)
```

## Architecture

Single-package Flutter app. Data flow: `models/` → `providers/` → `screens/`. No API — all persistence via **SQLite** (`sqflite`). State via **Provider** (`ChangeNotifierProvider` via `MultiProvider` in `main.dart`). Data loaded on first frame via `addPostFrameCallback` → `Future.wait`.

- **Database**: Singleton `DatabaseHelper` (`lib/database/`), **version 9**. Schema in `_onCreate`, migrations in `_onUpgrade`. `Completer` guards concurrent access. Initted before `runApp()`.
- **Auth**: SHA-256 via `crypto`. Login validates against `users` table. Session in `session` table. Default superadmin: `superadmin` / `admin123`. `auth.isAdmin` is true for both admin AND superadmin; `auth.isSuperadmin` for superadmin only.
- **Tables** (14): `users`, `complaints`, `announcements`, `lapaks`, `lapak_items`, `iuran`, `rw_info`, `session`, `communities`, `community_members`, `community_threads`, `community_comments`, `agenda`, `letters`.
- **Migration history**: v1→v2→v3→v4→v5(`iuran` recreated), v6(communities), v7(agenda+letters), v8(lapak_items), v9(rw_info photos + iuran.nama).
- **Navigation**: `Navigator.push`/`pop` only — no routing package. Use `slideInRoute(page)` from `lib/utils/page_transitions.dart` for smooth transitions on main targets.
- **Theme**: Material 3, `colorSchemeSeed: Colors.teal`.
- **Images**: `image_picker` for camera/gallery. File paths stored in DB (no upload). Lapak `imagePaths` is JSON-encoded via `jsonEncode`/`jsonDecode`.
- **PDF**: `pdf` + `printing` packages for auto-generating letter PDFs on approval (status → `selesai`).
- **`lib/widgets/`**: 4 reusable widgets — `EmptyState`, `SectionCard`, `DetailRow`, `StatusBadge`. `StatusBadge` uses `statusColor`/`statusIcon` from `lib/utils/status_helpers.dart`.
- **`lib/utils/`**: `page_transitions.dart` (slideInRoute), `status_helpers.dart` (statusColor, statusIcon).
- **`lib/constants/`**: `app_constants.dart` contains `UserRole`/`UserStatus` enums, `lapakCategories` (6), `complaintStatuses` (3).
- **All providers registered in `main.dart` + loaded via `Future.wait`** — `ComplaintProvider`, `LetterProvider`, etc. are available for `context.watch` anywhere without extra loading.
- **Data loading order**: `auth.restoreSession()` runs first, then `Future.wait` for all other providers.

## Models (`lib/models/`, 12 files)

All models follow the same pattern: `toDb()` / `fromDb()` with field names matching DB column names.

| File | Key fields |
|------|-----------|
| `user_model.dart` | `id`, `name`, `house`, `blok`(A default), `ktp`(16), `kk`(16), `password`, `role`(UserRole enum), `status`(UserStatus enum), `profilePhoto`, `housePhoto`, `createdAt` |
| `iuran_model.dart` | `id`, `userId`, `month`(01-12), `year`, `amount`, `isPaid`, `paidAmount`, `paidDate`, `nama`(default 'Iuran Bulanan', v9). Has `monthName` computed getter. |
| `complaint_model.dart` | `id`, `userId`, `title`, `description`, `status`(Menunggu/Diproses/Selesai), `date`, `imagePath` |
| `announcement_model.dart` | `id`, `title`, `body`, `date`, `author` |
| `lapak_model.dart` | `id`, `userId`, `userName`, `businessName`, `ownerName`, `description`, `phone`, `category`(from lapakCategories), `openHours`, `address`, `imagePaths`(List\<String\>, JSON-encoded), `createdAt` |
| `lapak_item_model.dart` | `id`, `lapakId`, `name`, `price`, `description`, `imagePath` |
| `rw_info_model.dart` | `rt`, `rw`, `ketuaRT`, `ketuaRW`, `totalWarga`, `totalKK`, `alamatKantor`, `kontak`, `ketuaRTPhoto`(v9), `ketuaRWPhoto`(v9). Singleton `id=1`. Has `copyWith`. |
| `community_*_model.dart` | (3 files) Community, thread, comment. `memberCount`/`commentCount` are computed (not stored). Communities use soft-delete (`status`='deleted'). |
| `agenda_model.dart` | `id`, `title`, `description`, `date`, `time`, `location` |
| `letter_model.dart` | `id`, `userId`, `userName`, `letterType`(8 types), `reason`, `status`, `date`, `adminNote`, `filePath` |

## Role system

| Role | Beyond prior role |
|------|-------------------|
| **Warga** | View announcements/RT info (read-only), submit complaints, add lapak, view own iuran, edit own profile, join/leave komunitas, buat utas & komentar, ajukan surat |
| **Admin (RT/RW)** | Add announcements, edit RT info, manage iuran (toggle/generate/batch/CRUD), approve/reject registrations, manage complaints, create/edit/delete komunitas, assign ketua, kelola pengajuan surat, atur agenda |
| **Superadmin** | Manage users (change roles, delete, add directly), exempt from iuran, edit RW info (photos+text) |

## Key feature rules

- **Registration**: KTP (16 digit) + KK (16 digit) mandatory, house photo optional. New users created as `pending`. Redirect to `PendingScreen`. Admin approves via gear → "Verifikasi Warga".
- **Complaints**: Only warga can submit. Admin sees all via gear → "Daftar Pengaduan". Status flow: **Menunggu → Diproses → Selesai** (admin updates in `ComplaintDetailScreen`).
- **FAB** (`+`): BottomSheet → "Tambah Lapak" (all) / "Lapor Masalah" (warga only) / "Ajukan Surat" (warga only — hidden for admin+). After `await Navigator.push`, guard `_load()` with `if (mounted)` check.
- **Iuran**: Per-user. Warga → summary + `nama` shown per item. Admin → total summary card + per-blok expansion tile + per-user toggle/edit/delete, batch list with edit/delete, generate dialog with `nama` field. Generate hanya untuk **approved users** (excluding superadmin). Superadmin tidak muncul di daftar per-blok admin. Seed data tidak ada (generate manual).
- **Lapak Items**: `lapak_items` table (v8). Items loaded per-lapak via `LapakProvider`. Can add/delete items. `canEdit` = only pemilik lapak (admin/superadmin NOT included). Price range (dotted format) shown in lapak list.
- **Homepage**: "Selamat datang" + role badge, **TableCalendar mini** + dot marker merah untuk agenda (`ValueKey('cal_$version')` + `_eventVersion` to force refresh), **daftar agenda hari terpilih**, notifikasi pengaduan & surat (admin only), **daftar pengajuan surat & pelaporan terbaru milik user** (warga only, gabung 5 item terbaru, tap ke detail), deskripsi app, info RT/RW (warga view) with photos, statistik warga per blok (admin only, with TweenAnimationBuilder counters), pengumuman (via SectionCard). Entrance animation: FadeTransition + SlideTransition staggered.
- **Komunitas**: Tab ke-4. Ketua dipilih dari dropdown user approved. Anggota join/leave, buat utas, komentar. Admin/superadmin + ketua bisa edit. Admin/superadmin bisa hapus (soft-delete). **Jadwal menggunakan date + time picker**.
- **Agenda**: Admin atur via gear → "Atur Agenda" atau FAB di `AgendaScreen` (admin only). 3 terdekat di homepage + "Lihat Semua". Field: judul, deskripsi, tanggal, jam, lokasi.
- **Pengajuan Surat**: Warga via FAB. 8 jenis surat (from `LetterModel.letterTypes`). Status: `menunggu` → `diproses` → `selesai` (auto-generate PDF via `pdf` package, stored at `{dbPath}/letter_files/`) / `ditolak`. Admin via gear. `LetterProvider.updateStatus()` triggers PDF generation when status = `selesai`.

## Navigation / Gear menu

| Screen | Route | Visible to |
|--------|-------|-----------|
| Verifikasi Warga | `AdminVerifyScreen` | Admin+ |
| Daftar Pengaduan | `ComplaintsScreen` | Admin+ |
| Pengajuan Surat | `AdminLetterScreen` | Admin+ |
| Atur Agenda | `AgendaScreen` | Admin+ (read-only for warga) |
| Manajemen User | `UserManagementScreen` | Superadmin |
| Homepage | `HomeScreen` | All |
| Iuran | `IuranScreen` | All (admin view for admin+) |

## Provider key methods

- **`IuranProvider`**: `loadAllIuran`, `iuranByUser`, `markAsPaid/Unpaid`, `updateAmount`/`updateIuranNominal`, `generateForUser` (returns `bool`) / `generateForUsers` (returns `int`, with `nama` param), `deleteIuranRecord`, `deleteIuranBatch`, `updateBatchNominal`, `getIuranBatches` (aggregated per nama+year), `totalForUser`, `paidCountForUser`, `unpaidCountForUser`, `totalPaidForUser`, `totalPaid`, `totalUnpaid`. `loadAllIuran` + `loadUsers` called in `_AdminIuranBodyState.initState`.
- **`UserProvider`**: `approvedUsers` + `getUsersByBlock` exclude superadmin. `loadUsers` called in admin iuran initState.
- **`LapakProvider`**: Caches items per lapak in `_itemsByLapak`. Methods: `itemsForLapak`, `itemCountForLapak`, `minPriceForLapak`, `maxPriceForLapak`, `addItem`, `deleteItem`, `updateItem`.
- **`LetterProvider`**: `_generatePdf(LetterModel)` auto-called on `updateStatus` when new status = `selesai` (A4 PDF with letter type, applicant, date, reason, RT signature).
- **`CommunityProvider`**: Soft-delete communities (set `status='deleted'`). `createCommunity` auto-adds ketua as member.
- **`RwInfoProvider`**: `loadInfo` + `updateInfo`. Singleton row `id=1`. Photos editable by superadmin only.

## Quirks

- **Windows build**: Spaces in project path break Kotlin daemon. Workaround in `android/gradle.properties`. If reappears, delete `$HOME\.kotlin\` and `flutter clean`.
- **DateFormat**: Use `await initializeDateFormatting('id')` (import `package:intl/date_symbol_data_local.dart`), NOT `Intl.defaultLocale`.
- **DropdownButtonFormField**: Use `initialValue` parameter (not `value` — deprecated after Flutter 3.33). Add `isDense: true` in `InputDecoration` to prevent overflow.
- **RadioListTile**: Add `toggleable: true` to avoid deprecation warnings with `groupValue`/`onChanged` after Flutter 3.33.
- **`withValues(alpha:)`**: Used throughout (not `withOpacity` — deprecated).
- **Error handling**: Every `_submit()` must be `async`, `await` the provider call, wrapped in `try/catch`, show SnackBar. Use `_loading` bool to disable button and show spinner.
- **`mounted` check**: Always guard `context.read`/`Navigator.push` after `await` with `if (mounted)`.
- **TableCalendar markers**: Must use `calendarBuilders` → `markerBuilder` custom widget (default marker too small). Dot color: `theme.colorScheme.error`. Add `key: ValueKey('cal_$version')` + `setState(() {})` in `didUpdateWidget` + increment version in `_buildEventMap()` to force marker refresh when data changes. **Event map uses string keys** (`'YYYY-MM-DD'`) to avoid `DateTime` precision mismatches in lookup. If `markerBuilder` still doesn't render, switch to `defaultDayBuilder` in `calendarBuilders` that directly checks `_getEventsForDay()` and renders dot manually — bypasses `eventLoader`/`markerBuilder` pipeline entirely.
- **Hero images**: Applied to lapak images (`lapak_img_{lapakId}_{index}`) and profile avatar (`profile_avatar_{userId}`).
- **Status helpers**: `statusColor(status)` — menunggu=red, diproses=orange, selesai=green, ditolak=red. `statusIcon(status)` — hourglass_empty, engineering, check_circle, cancel.
- **Empty states**: Use `EmptyState` widget from `lib/widgets/empty_state.dart` (centered icon + title + optional subtitle).
- **_RupiahInputFormatter**: Custom `TextInputFormatter` at bottom of `add_lapak_item_screen.dart` for dotted Rupiah input. Used in iuran dialogs too.
- **_StatItem regex quirk**: `_StatItem` (`iuran_screen.dart:887`) uses `replaceAllMapped` with regex `[\d.]+` — NOT `\d+`. Values like `"Rp 5.000"` have thousands separator dots; `\d+` matches `"5"` and `"000"` separately and both get replaced with the full animated number, producing `"Rp 5000.5000"`.
- **Lapak `canEdit`**: Only pemilik lapak (`lapak.userId == auth.userId`). Admin/superadmin NOT included.
- **RW info `canEdit`**: Only `auth.isSuperadmin`.
- **Iuran generation**: Guard with `_generating` bool to prevent double-click crash. Superadmin excluded from generate + per-blok listing + totals.
- **Superadmin filtering**: `approvedUsers`, `getUsersByBlock`, `blockCounts`, `userCount` in iuran totals — all exclude superadmin.
- **Ajukan Surat**: Hidden in FAB for admin+ users.
- **Iuran seed data**: Removed from `database_helper.dart`. Iuran is generated manually by admin.
- **Iuran ID format**: `generateForUser` uses `$userId-$year-$month-$safeNama` as record ID (not just `$userId-$year-$month`). `_safeNama` helper strips non-alphanumeric chars. `generateForUser` checks uniqueness on `userId + year + nama` (not `userId + year` alone).
- **`imagePaths` in LapakModel**: Stored as JSON string in DB. Use `jsonEncode`/`jsonDecode` for serialization.

## Production readiness checklist (untuk deployment publik)

### 🔴 Keamanan & Kredensial
- [ ] Hapus/ubah password superadmin `admin123` — ganti dengan generate acak saat first run
- [ ] Buat release keystore (`.jks`) dan simpan di `android/key.properties` (already in .gitignore)
- [ ] Set signing config release di `android/app/build.gradle.kts` pakai `signingConfigs.release`
- [ ] Tambah `android:allowBackup="false"` di `android/app/src/main/AndroidManifest.xml`

### 🟡 Konfigurasi Aplikasi
- [ ] Ganti Application ID `com.siwarga.siwarga` jadi unik per RT/RW
- [ ] Update label & icon aplikasi (bukan default Flutter)
- [ ] Ganti placeholder data default (nama, kontak, alamat di seed data & model defaults)
- [ ] Update versi app di `pubspec.yaml`

### 🟠 Privasi & Legal
- [ ] Buat kebijakan privasi (app menyimpan KTP, KK, alamat, dll)
- [ ] Tambahkan permission rationale untuk kamera/gallery di UI

### 🟣 Kode & Stabilitas
- [ ] ProGuard/R8 rules untuk `sqflite` dan `pdf` agar tidak corrupt di release build
- [ ] Ganti splash screen default dengan logo resmi RT/RW
- [ ] Tambahkan error reporting / crash logging
