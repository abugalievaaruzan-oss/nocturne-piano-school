import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/student_profile.dart';

/// Шифрованное хранилище персональных данных ученика:
/// iOS — Keychain, Android — Keystore (EncryptedSharedPreferences).
class SecureStorageService {
  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  final FlutterSecureStorage _storage;

  static const String _nameKey = 'student_name';
  static const String _phoneKey = 'student_phone';
  static const Duration _timeout = Duration(seconds: 3);

  Future<StudentProfile> readProfile() async {
    try {
      final name = await _storage.read(key: _nameKey).timeout(_timeout);
      final phone = await _storage.read(key: _phoneKey).timeout(_timeout);
      return StudentProfile(name: name ?? '', phone: phone ?? '');
    } catch (_) {
      // Никогда не роняем холодный старт из-за хранилища.
      return const StudentProfile.empty();
    }
  }

  Future<void> saveProfile(StudentProfile profile) async {
    try {
      await _storage.write(key: _nameKey, value: profile.name);
      await _storage.write(key: _phoneKey, value: profile.phone);
    } catch (_) {
      // ignore: запись не критична для работы приложения
    }
  }

  Future<void> clear() async {
    try {
      await _storage.delete(key: _nameKey);
      await _storage.delete(key: _phoneKey);
    } catch (_) {
      // ignore
    }
  }
}
