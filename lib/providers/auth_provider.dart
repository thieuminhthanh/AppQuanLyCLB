import 'package:flutter/foundation.dart';
import '../core/constants/seed_data.dart';
import '../models/models.dart';
import '../services/storage_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._storage);

  final StorageService _storage;

  List<ClubMember> _members = List.of(SeedData.members);
  ClubMember? _currentUser;
  bool _initialized = false;

  List<ClubMember> get members => List.unmodifiable(_members);
  ClubMember? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  bool get initialized => _initialized;

  Future<void> load() async {
    final storedMembers = await _storage.getMembers();
    if (storedMembers != null && storedMembers.isNotEmpty) {
      _members = storedMembers;
    }

    final savedUsername = await _storage.getCurrentUsername();
    if (savedUsername != null && savedUsername.isNotEmpty) {
      final matched = _members.where((m) => m.username == savedUsername);
      if (matched.isNotEmpty) {
        _currentUser = matched.first;
      }
    }
    _initialized = true;
    notifyListeners();
  }

  String? login(String rawUsername, String rawPassword) {
    final username = rawUsername.trim().toLowerCase();
    final password = rawPassword.trim();

    if (username.isEmpty || password.isEmpty) {
      return 'Vui lòng nhập đầy đủ tên đăng nhập và mật khẩu.';
    }

    final matched = _members.where((m) => m.username.toLowerCase() == username);
    if (matched.isEmpty) {
      return 'Không tìm thấy tài khoản "$username" trong danh sách CLB.';
    }

    final user = matched.first;
    if (user.password != password) {
      return 'Mật khẩu không chính xác. (Gợi ý: ngày tháng năm sinh ddmmyyyy)';
    }

    _currentUser = user;
    _storage.saveCurrentUsername(user.username);
    notifyListeners();
    return null;
  }

  Future<void> logout() async {
    _currentUser = null;
    await _storage.clearCurrentUser();
    notifyListeners();
  }

  Future<void> updateCurrentProfile({
    required String studentCode,
    required String email,
    required String phone,
    required String className,
  }) async {
    final user = _currentUser;
    if (user == null) return;

    final updated = user.copyWith(
      studentCode: studentCode.trim(),
      email: email.trim(),
      phone: phone.trim(),
      className: className.trim(),
    );

    final index = _members.indexWhere((m) => m.id == user.id);
    if (index != -1) {
      _members[index] = updated;
    }
    _currentUser = updated;
    await _storage.saveMembers(_members);
    notifyListeners();
  }

  Future<void> updateAvatar(String avatarPath) async {
    final user = _currentUser;
    if (user == null) return;

    final updated = user.copyWith(avatarAsset: avatarPath.trim());
    final index = _members.indexWhere((m) => m.id == user.id);
    if (index != -1) {
      _members[index] = updated;
    }
    _currentUser = updated;
    await _storage.saveMembers(_members);
    notifyListeners();
  }

  Future<void> updateMember(ClubMember updated) async {
    final index = _members.indexWhere((m) => m.id == updated.id);
    if (index != -1) {
      _members[index] = updated;
    }
    if (_currentUser?.id == updated.id) {
      _currentUser = updated;
    }
    await _storage.saveMembers(_members);
    notifyListeners();
  }

  Future<String?> addMember(ClubMember member) async {
    final exists = _members.any(
      (m) => m.username.toLowerCase() == member.username.toLowerCase(),
    );
    if (exists) {
      return 'Tên đăng nhập "${member.username}" đã tồn tại trong CLB.';
    }
    _members.add(member);
    await _storage.saveMembers(_members);
    notifyListeners();
    return null;
  }

  Future<void> deleteMember(String memberId) async {
    if (_currentUser?.id == memberId) return;
    _members.removeWhere((m) => m.id == memberId);
    await _storage.saveMembers(_members);
    notifyListeners();
  }
}
