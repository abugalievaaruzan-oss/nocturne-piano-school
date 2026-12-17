import 'package:flutter/foundation.dart';

import '../models/student_profile.dart';
import '../services/secure_storage_service.dart';

class ProfileProvider extends ChangeNotifier {
  ProfileProvider(this._secure);

  final SecureStorageService _secure;
  StudentProfile _profile = const StudentProfile.empty();

  StudentProfile get profile => _profile;

  Future<void> load() async {
    _profile = await _secure.readProfile();
    notifyListeners();
  }

  Future<void> save(StudentProfile profile) async {
    _profile = profile;
    notifyListeners();
    await _secure.saveProfile(profile);
  }

  Future<void> clear() async {
    _profile = const StudentProfile.empty();
    notifyListeners();
    await _secure.clear();
  }
}
