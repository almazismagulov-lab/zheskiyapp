// =============================================================
// services/supabase_service.dart
// Все операции с Supabase: Auth + Profiles + Tickets
// =============================================================

import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/app_user.dart';
import '../models/ticket.dart';

class SupabaseService {
  SupabaseService._();
  static final SupabaseService instance = SupabaseService._();

  SupabaseClient get _client => Supabase.instance.client;

  // ── AUTH ─────────────────────────────────────────────────

  /// Регистрация нового пользователя
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    return await _client.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': fullName},
    );
  }

  /// Вход
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  /// Выход
  Future<void> signOut() async => await _client.auth.signOut();

  /// Текущий пользователь Supabase Auth
  User? get currentAuthUser => _client.auth.currentUser;

  /// Поток изменений сессии
  Stream<AuthState> get authStateStream => _client.auth.onAuthStateChange;

  // ── PROFILES ─────────────────────────────────────────────

  /// Получить профиль по ID
  Future<AppUser?> getProfile(String userId) async {
    final data = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();
    if (data == null) return null;
    return AppUser.fromMap(data);
  }

  /// Получить всех пользователей (только для admin)
  Future<List<AppUser>> getAllUsers() async {
    final data = await _client
        .from('profiles')
        .select()
        .order('created_at', ascending: false);
    return (data as List).map((m) => AppUser.fromMap(m)).toList();
  }

  /// Получить операторов (для назначения заявок)
  Future<List<AppUser>> getOperators() async {
    final data = await _client
        .from('profiles')
        .select()
        .inFilter('role', ['operator', 'admin'])
        .order('full_name');
    return (data as List).map((m) => AppUser.fromMap(m)).toList();
  }

  /// Изменить роль пользователя (только admin)
  Future<void> updateUserRole(String userId, UserRole role) async {
    await _client
        .from('profiles')
        .update({'role': role.value})
        .eq('id', userId);
  }

  /// Обновить имя профиля
  Future<void> updateFullName(String userId, String fullName) async {
    await _client
        .from('profiles')
        .update({'full_name': fullName})
        .eq('id', userId);
  }

  // ── TICKETS ──────────────────────────────────────────────

  /// Получить все заявки (с именами создателя и исполнителя)
  Future<List<Ticket>> getTickets() async {
    final data = await _client
        .from('tickets')
        .select('''
          *,
          created_by_profile:profiles!tickets_created_by_fkey(full_name, email),
          assigned_to_profile:profiles!tickets_assigned_to_fkey(full_name, email)
        ''')
        .order('created_at', ascending: false);
    return (data as List).map((m) => Ticket.fromMap(m)).toList();
  }

  /// Создать заявку
  Future<Ticket> createTicket(Ticket ticket) async {
    final data = await _client
        .from('tickets')
        .insert(ticket.toInsertMap())
        .select('''
          *,
          created_by_profile:profiles!tickets_created_by_fkey(full_name, email),
          assigned_to_profile:profiles!tickets_assigned_to_fkey(full_name, email)
        ''')
        .single();
    return Ticket.fromMap(data);
  }

  /// Обновить заявку (статус, приоритет, исполнитель)
  Future<Ticket> updateTicket(Ticket ticket) async {
    final data = await _client
        .from('tickets')
        .update(ticket.toUpdateMap())
        .eq('id', ticket.id!)
        .select('''
          *,
          created_by_profile:profiles!tickets_created_by_fkey(full_name, email),
          assigned_to_profile:profiles!tickets_assigned_to_fkey(full_name, email)
        ''')
        .single();
    return Ticket.fromMap(data);
  }

  /// Удалить заявку (только admin)
  Future<void> deleteTicket(int id) async {
    await _client.from('tickets').delete().eq('id', id);
  }

  /// Получить заявки конкретного пользователя
  Future<List<Ticket>> getMyTickets(String userId) async {
    final data = await _client
        .from('tickets')
        .select('''
          *,
          created_by_profile:profiles!tickets_created_by_fkey(full_name, email),
          assigned_to_profile:profiles!tickets_assigned_to_fkey(full_name, email)
        ''')
        .eq('created_by', userId)
        .order('created_at', ascending: false);
    return (data as List).map((m) => Ticket.fromMap(m)).toList();
  }
}
