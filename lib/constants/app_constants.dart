enum UserRole {
  warga,
  admin,
  superadmin;

  String get label {
    switch (this) {
      case UserRole.warga:
        return 'Warga';
      case UserRole.admin:
        return 'Admin';
      case UserRole.superadmin:
        return 'Superadmin';
    }
  }

  String get value {
    switch (this) {
      case UserRole.warga:
        return 'warga';
      case UserRole.admin:
        return 'admin';
      case UserRole.superadmin:
        return 'superadmin';
    }
  }

  static UserRole fromString(String s) {
    switch (s) {
      case 'admin':
        return UserRole.admin;
      case 'superadmin':
        return UserRole.superadmin;
      default:
        return UserRole.warga;
    }
  }
}

enum UserStatus {
  pending,
  approved,
  rejected;

  String get value {
    switch (this) {
      case UserStatus.pending:
        return 'pending';
      case UserStatus.approved:
        return 'approved';
      case UserStatus.rejected:
        return 'rejected';
    }
  }

  static UserStatus fromString(String s) {
    switch (s) {
      case 'approved':
        return UserStatus.approved;
      case 'rejected':
        return UserStatus.rejected;
      default:
        return UserStatus.pending;
    }
  }
}

const List<String> lapakCategories = [
  'Kuliner',
  'Fashion',
  'Jasa',
  'Elektronik',
  'Pertanian',
  'Lainnya',
];

const List<String> complaintStatuses = [
  'Menunggu',
  'Diproses',
  'Selesai',
];
