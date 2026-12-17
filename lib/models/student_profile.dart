/// Контактные данные ученика. Хранятся в зашифрованном хранилище
/// (iOS Keychain / Android Keystore) через flutter_secure_storage.
class StudentProfile {
  const StudentProfile({required this.name, required this.phone});

  const StudentProfile.empty()
      : name = '',
        phone = '';

  final String name;
  final String phone;

  bool get isComplete => name.trim().isNotEmpty && phone.trim().isNotEmpty;

  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((String p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '♪';
    return parts.take(2).map((String p) => p[0].toUpperCase()).join();
  }
}
