// =============================================================
// providers/auth_provider.dart
// Управление сессией и профилем пользователя
// =============================================================
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/app_user.dart';
import '../services/supabase_service.dart';

enum AuthStatus { loading, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  final _svc = SupabaseService.instance;

  AuthStatus _status = AuthStatus.loading;
  AppUser? _currentUser;
  String? _error;

  AuthStatus get status => _status;
  AppUser? get currentUser => _currentUser;
  String? get error => _error;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  bool get isOperator => _currentUser?.isOperator ?? false;

  AuthProvider() {
    _init();
  }

  Future<void> _init() async {
    // Слушаем изменения сессии
    _svc.authStateStream.listen((state) async {
      if (state.event == AuthChangeEvent.signedIn ||
          state.event == AuthChangeEvent.tokenRefreshed) {
        await _loadProfile(state.session?.user.id);
      } else if (state.event == AuthChangeEvent.signedOut) {
        _currentUser = null;
        _status = AuthStatus.unauthenticated;
        notifyListeners();
      }
    });

    // Проверяем текущую сессию при старте
    final user = _svc.currentAuthUser;
    if (user != null) {
      await _loadProfile(user.id);
    } else {
      _status = AuthStatus.unauthenticated;
      notifyListeners();
    }
  }

  Future<void> _loadProfile(String? userId) async {
  if (userId == null) {
    _status = AuthStatus.unauthenticated;
    notifyListeners();
    return;
  }
  try {
    _currentUser = await _svc.getProfile(userId);
    // Если профиль не найден — создаём на лету
    if (_currentUser == null) {
      await _createProfileIfMissing(userId);
      _currentUser = await _svc.getProfile(userId);
    }
    _status = _currentUser != null
        ? AuthStatus.authenticated
        : AuthStatus.unauthenticated;
  } catch (e) {
    debugPrint('Profile load error: $e');
    _status = AuthStatus.unauthenticated;
  }
  notifyListeners();
}

Future<void> _createProfileIfMissing(String userId) async {
  try {
    final authUser = _svc.currentAuthUser;
    if (authUser == null) return;
    await Supabase.instance.client.from('profiles').insert({
      'id': userId,
      'email': authUser.email ?? '',
      'full_name': authUser.userMetadata?['full_name'] ?? '',
      'role': 'user',
    });
  } catch (e) {
    debugPrint('Create profile error: $e');
  }
}

  Future<String?> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    _error = null;
    try {
      await _svc.signUp(email: email, password: password, fullName: fullName);
      return null; // успех
    } on AuthException catch (e) {
      _error = e.message;
      notifyListeners();
      return e.message;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return e.toString();
    }
  }

  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    _error = null;
    try {
      await _svc.signIn(email: email, password: password);
      return null;
    } on AuthException catch (e) {
      _error = _translateError(e.message);
      notifyListeners();
      return _error;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return _error;
    }
  }

  Future<void> signOut() async {
    await _svc.signOut();
  }

  /// Перезагрузить профиль (например после смены роли)
  Future<void> refreshProfile() async {
    final user = _svc.currentAuthUser;
    if (user != null) await _loadProfile(user.id);
  }

  String _translateError(String msg) {
    if (msg.contains('Invalid login')) return 'Неверный email или пароль';
    if (msg.contains('Email not confirmed')) return 'Подтвердите email';
    if (msg.contains('already registered')) return 'Этот email уже зарегистрирован';
    return msg;
  }
}
