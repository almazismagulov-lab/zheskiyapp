// =============================================================
// screens/admin/admin_screen.dart — Главная админ-панель
// =============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/ticket.dart';
import '../../providers/ticket_provider.dart';
import '../../services/export_service.dart';
import 'user_management_screen.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1120),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F1120),
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: const Color(0xFF1A1D2E),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF252840))),
            child: const Icon(Icons.arrow_back_rounded,
                color: Colors.white70, size: 18),
          ),
        ),
        title: const Text('Панель администратора',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
      ),
      body: Consumer<TicketProvider>(
        builder: (context, tp, _) => SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Статистика ──────────────────────────────
              _sectionTitle('Статистика заявок'),
              const SizedBox(height: 12),
              _statsGrid(tp),
              const SizedBox(height: 20),

              // ── Прогресс-бары ───────────────────────────
              _sectionTitle('Распределение по статусам'),
              const SizedBox(height: 12),
              _statusBars(tp),
              const SizedBox(height: 20),

              // ── Приоритеты ──────────────────────────────
              _sectionTitle('Распределение по приоритетам'),
              const SizedBox(height: 12),
              _priorityBars(tp),
              const SizedBox(height: 20),

              // ── Действия ────────────────────────────────
              _sectionTitle('Управление'),
              const SizedBox(height: 12),
              _actionCard(
                icon: Icons.people_rounded,
                title: 'Управление пользователями',
                subtitle: 'Просмотр, смена ролей',
                color: const Color(0xFF7C6FF7),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const UserManagementScreen()),
                ),
              ),
              const SizedBox(height: 10),
              _actionCard(
                icon: Icons.download_rounded,
                title: 'Экспортировать заявки',
                subtitle: 'Сохранить в CSV (Excel)',
                color: const Color(0xFF4ECDC4),
                onTap: () => _export(context, tp),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) => Text(
        text,
        style: const TextStyle(
            color: Color(0xFF8890B5),
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8),
      );

  Widget _statsGrid(TicketProvider tp) {
    final total = tp.totalCount;
    return Row(
      children: [
        _bigStat('Всего', total, const Color(0xFF7C6FF7)),
        const SizedBox(width: 10),
        _bigStat('Новых', tp.countByStatus(TicketStatus.newTicket),
            const Color(0xFF7C6FF7)),
        const SizedBox(width: 10),
        _bigStat('В работе', tp.countByStatus(TicketStatus.inProgress),
            const Color(0xFFFFB347)),
        const SizedBox(width: 10),
        _bigStat('Готово', tp.countByStatus(TicketStatus.done),
            const Color(0xFF4ECDC4)),
      ],
    );
  }

  Widget _bigStat(String label, int val, Color color) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1D2E),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withOpacity(0.2)),
          ),
          child: Column(
            children: [
              Text('$val',
                  style: TextStyle(
                      color: color,
                      fontSize: 24,
                      fontWeight: FontWeight.w800)),
              Text(label,
                  style: const TextStyle(
                      color: Color(0xFF4A5070), fontSize: 10),
                  textAlign: TextAlign.center),
            ],
          ),
        ),
      );

  Widget _statusBars(TicketProvider tp) {
    final total = tp.totalCount == 0 ? 1 : tp.totalCount;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1D2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF252840)),
      ),
      child: Column(
        children: TicketStatus.values.map((s) {
          final count = tp.countByStatus(s);
          final pct = count / total;
          final color = _statusColor(s);
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(s.label,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 13)),
                    Text('$count',
                        style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.w700,
                            fontSize: 13)),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: pct,
                    backgroundColor:
                        const Color(0xFF252840),
                    color: color,
                    minHeight: 8,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _priorityBars(TicketProvider tp) {
    final total = tp.totalCount == 0 ? 1 : tp.totalCount;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1D2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF252840)),
      ),
      child: Column(
        children: TicketPriority.values.map((p) {
          final count = tp.countByPriority(p);
          final pct = count / total;
          final color = _priorityColor(p);
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(p.label,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 13)),
                    Text('$count',
                        style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.w700,
                            fontSize: 13)),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: pct,
                    backgroundColor: const Color(0xFF252840),
                    color: color,
                    minHeight: 8,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _actionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1D2E),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withOpacity(0.2)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 14)),
                    Text(subtitle,
                        style: const TextStyle(
                            color: Color(0xFF8890B5), fontSize: 12)),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded,
                  size: 14, color: color.withOpacity(0.6)),
            ],
          ),
        ),
      );

  static Color _statusColor(TicketStatus s) {
    switch (s) {
      case TicketStatus.newTicket:  return const Color(0xFF7C6FF7);
      case TicketStatus.inProgress: return const Color(0xFFFFB347);
      case TicketStatus.done:       return const Color(0xFF4ECDC4);
    }
  }

  static Color _priorityColor(TicketPriority p) {
    switch (p) {
      case TicketPriority.low:    return const Color(0xFF4ECDC4);
      case TicketPriority.medium: return const Color(0xFFFFB347);
      case TicketPriority.high:   return const Color(0xFFFF6B6B);
    }
  }

  Future<void> _export(BuildContext context, TicketProvider tp) async {
    try {
      await ExportService.instance.exportTicketsToCsv(tp.tickets);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Ошибка экспорта: $e')));
      }
    }
  }
}
