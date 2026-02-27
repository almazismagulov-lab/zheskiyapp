// =============================================================
// providers/ticket_provider.dart
// Управление заявками — загрузка, создание, обновление, удаление
// =============================================================

import 'package:flutter/foundation.dart';
import '../models/app_user.dart';
import '../models/ticket.dart';
import '../services/supabase_service.dart';

class TicketProvider extends ChangeNotifier {
  final _svc = SupabaseService.instance;

  List<Ticket> _tickets = [];
  TicketStatus? _statusFilter;
  TicketPriority? _priorityFilter;
  bool _isLoading = false;
  String? _error;

  // ── Getters ──────────────────────────────────────────────

  List<Ticket> get tickets {
    var list = _tickets;
    if (_statusFilter != null) {
      list = list.where((t) => t.status == _statusFilter).toList();
    }
    if (_priorityFilter != null) {
      list = list.where((t) => t.priority == _priorityFilter).toList();
    }
    return list;
  }

  bool get isLoading => _isLoading;
  String? get error => _error;
  TicketStatus? get statusFilter => _statusFilter;
  TicketPriority? get priorityFilter => _priorityFilter;

  int get totalCount => _tickets.length;
  int countByStatus(TicketStatus s) =>
      _tickets.where((t) => t.status == s).length;
  int countByPriority(TicketPriority p) =>
      _tickets.where((t) => t.priority == p).length;

  // ── Actions ──────────────────────────────────────────────

  Future<void> loadTickets(AppUser user) async {
    _setLoading(true);
    try {
      // Обычный пользователь видит только свои
      if (user.isUser) {
        _tickets = await _svc.getMyTickets(user.id);
      } else {
        _tickets = await _svc.getTickets();
      }
      _error = null;
    } catch (e) {
      _error = 'Ошибка загрузки: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<String?> addTicket({
    required String title,
    required String description,
    required TicketPriority priority,
    required String createdById,
  }) async {
    try {
      final t = Ticket(
        title: title.trim(),
        description: description.trim(),
        priority: priority,
        createdById: createdById,
        createdAt: DateTime.now(),
      );
      final saved = await _svc.createTicket(t);
      _tickets.insert(0, saved);
      notifyListeners();
      return null;
    } catch (e) {
      return 'Ошибка создания: $e';
    }
  }

  Future<String?> updateTicket(Ticket ticket) async {
    try {
      final updated = await _svc.updateTicket(ticket);
      final idx = _tickets.indexWhere((t) => t.id == ticket.id);
      if (idx != -1) {
        _tickets[idx] = updated;
        notifyListeners();
      }
      return null;
    } catch (e) {
      return 'Ошибка обновления: $e';
    }
  }

  Future<String?> deleteTicket(int id) async {
    try {
      await _svc.deleteTicket(id);
      _tickets.removeWhere((t) => t.id == id);
      notifyListeners();
      return null;
    } catch (e) {
      return 'Ошибка удаления: $e';
    }
  }

  void setStatusFilter(TicketStatus? s) {
    _statusFilter = s;
    notifyListeners();
  }

  void setPriorityFilter(TicketPriority? p) {
    _priorityFilter = p;
    notifyListeners();
  }

  void clearFilters() {
    _statusFilter = null;
    _priorityFilter = null;
    notifyListeners();
  }

  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }
}
