// =============================================================
// providers/user_provider.dart
// Управление пользователями (для admin-панели)
// =============================================================

import 'package:flutter/foundation.dart';
import '../models/app_user.dart';
import '../services/supabase_service.dart';

class UserProvider extends ChangeNotifier {
  final _svc = SupabaseService.instance;

  List<AppUser> _users = [];
  List<AppUser> _operators = [];
  bool _isLoading = false;
  String? _error;

  List<AppUser> get users => _users;
  List<AppUser> get operators => _operators;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadUsers() async {
    _isLoading = true;
    notifyListeners();
    try {
      _users = await _svc.getAllUsers();
      _error = null;
    } catch (e) {
      _error = 'Ошибка загрузки пользователей: $e';
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadOperators() async {
    try {
      _operators = await _svc.getOperators();
      notifyListeners();
    } catch (_) {}
  }

  Future<String?> changeRole(String userId, UserRole role) async {
    try {
      await _svc.updateUserRole(userId, role);
      final idx = _users.indexWhere((u) => u.id == userId);
      if (idx != -1) {
        _users[idx] = _users[idx].copyWith(role: role);
        notifyListeners();
      }
      return null;
    } catch (e) {
      return 'Ошибка смены роли: $e';
    }
  }
}
