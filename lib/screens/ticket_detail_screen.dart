// =============================================================
// screens/ticket_detail_screen.dart
// =============================================================

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/ticket.dart';
import '../providers/auth_provider.dart';
import '../providers/ticket_provider.dart';
import '../providers/user_provider.dart';
import '../models/app_user.dart';
import '../widgets/ticket_card.dart';

class TicketDetailScreen extends StatefulWidget {
  final Ticket ticket;
  const TicketDetailScreen({super.key, required this.ticket});
  @override
  State<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends State<TicketDetailScreen> {
  late TicketStatus _status;
  late TicketPriority _priority;
  String? _assignedToId;
  String? _assignedToName;
  bool _saving = false;
  List<AppUser> _operators = [];

  @override
  void initState() {
    super.initState();
    _status = widget.ticket.status;
    _priority = widget.ticket.priority;
    _assignedToId = widget.ticket.assignedToId;
    _assignedToName = widget.ticket.assignedToName;
    _loadOperators();
  }

  Future<void> _loadOperators() async {
    final up = context.read<UserProvider>();
    await up.loadOperators();
    if (mounted) setState(() => _operators = up.operators);
  }

  bool get _changed =>
      _status != widget.ticket.status ||
      _priority != widget.ticket.priority ||
      _assignedToId != widget.ticket.assignedToId;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final color = AppColors.statusColor(_status);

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
        title: Text('#${widget.ticket.id} · Заявка',
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        actions: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: (_changed && auth.isOperator)
                ? Padding(
                    key: const ValueKey('save'),
                    padding: const EdgeInsets.only(right: 12),
                    child: FilledButton(
                      onPressed: _saving ? null : _save,
                      style: FilledButton.styleFrom(
                          backgroundColor: color,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10))),
                      child: _saving
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white))
                          : const Text('Сохранить',
                              style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13)),
                    ),
                  )
                : const SizedBox.shrink(key: ValueKey('empty')),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Заголовочная карточка
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    color.withOpacity(0.12),
                    const Color(0xFF1A1D2E)
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: color.withOpacity(0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                            color: color.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(10)),
                        child: Icon(
                            AppColors.statusIcon(_status),
                            color: color,
                            size: 20),
                      ),
                      const SizedBox(width: 10),
                      _statusPill(_status, color),
                      const SizedBox(width: 8),
                      _priorityPill(_priority),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(widget.ticket.title,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          height: 1.3)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.access_time_rounded,
                          size: 12, color: Color(0xFF4A5070)),
                      const SizedBox(width: 4),
                      Text(
                          DateFormat('dd.MM.yyyy HH:mm')
                              .format(widget.ticket.createdAt),
                          style: const TextStyle(
                              color: Color(0xFF4A5070), fontSize: 11)),
                      if (widget.ticket.createdByName != null) ...[
                        const SizedBox(width: 10),
                        const Icon(Icons.person_outline_rounded,
                            size: 12, color: Color(0xFF4A5070)),
                        const SizedBox(width: 4),
                        Text(widget.ticket.createdByName!,
                            style: const TextStyle(
                                color: Color(0xFF4A5070), fontSize: 11)),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Описание
            _section('Описание', Icons.notes_rounded,
                Text(widget.ticket.description,
                    style: const TextStyle(
                        color: Color(0xFFB0B8D4),
                        fontSize: 14,
                        height: 1.6))),
            const SizedBox(height: 14),

            // Управление (только для операторов)
            if (auth.isOperator) ...[
              _section(
                'Управление заявкой',
                Icons.settings_rounded,
                Column(
                  children: [
                    // Статус
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Статус',
                          style: TextStyle(
                              color: Color(0xFF8890B5),
                              fontSize: 12,
                              fontWeight: FontWeight.w600)),
                    ),
                    const SizedBox(height: 8),
                    ...TicketStatus.values.map((s) {
                      final c = AppColors.statusColor(s);
                      return GestureDetector(
                        onTap: () => setState(() => _status = s),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 11),
                          decoration: BoxDecoration(
                            color: _status == s
                                ? c.withOpacity(0.12)
                                : const Color(0xFF252840),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: _status == s
                                    ? c.withOpacity(0.5)
                                    : Colors.transparent,
                                width: 1.5),
                          ),
                          child: Row(
                            children: [
                              Icon(AppColors.statusIcon(s), color: c, size: 16),
                              const SizedBox(width: 10),
                              Text(s.label,
                                  style: TextStyle(
                                      color: _status == s
                                          ? c
                                          : const Color(0xFF8890B5),
                                      fontWeight: _status == s
                                          ? FontWeight.w700
                                          : FontWeight.normal,
                                      fontSize: 13)),
                              const Spacer(),
                              if (_status == s)
                                Icon(Icons.check_circle_rounded,
                                    color: c, size: 16),
                            ],
                          ),
                        ),
                      );
                    }),

                    const SizedBox(height: 12),
                    // Приоритет
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Приоритет',
                          style: TextStyle(
                              color: Color(0xFF8890B5),
                              fontSize: 12,
                              fontWeight: FontWeight.w600)),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: TicketPriority.values.map((p) {
                        final c = AppColors.priorityColor(p);
                        final sel = _priority == p;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                                right:
                                    p != TicketPriority.high ? 8 : 0),
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _priority = p),
                              child: AnimatedContainer(
                                duration:
                                    const Duration(milliseconds: 180),
                                padding: const EdgeInsets.symmetric(
                                    vertical: 10),
                                decoration: BoxDecoration(
                                  color: sel
                                      ? c.withOpacity(0.12)
                                      : const Color(0xFF252840),
                                  borderRadius:
                                      BorderRadius.circular(10),
                                  border: Border.all(
                                      color: sel
                                          ? c
                                          : Colors.transparent,
                                      width: 1.5),
                                ),
                                child: Center(
                                  child: Text(p.label,
                                      style: TextStyle(
                                          color: sel
                                              ? c
                                              : const Color(0xFF8890B5),
                                          fontSize: 12,
                                          fontWeight: sel
                                              ? FontWeight.w700
                                              : FontWeight.normal)),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    // Исполнитель
                    if (_operators.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text('Исполнитель',
                            style: TextStyle(
                                color: Color(0xFF8890B5),
                                fontSize: 12,
                                fontWeight: FontWeight.w600)),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: _assignedToId,
                        dropdownColor: const Color(0xFF1A1D2E),
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.person_rounded,
                              color: Color(0xFF4A5070), size: 18),
                        ),
                        items: [
                          const DropdownMenuItem(
                              value: null,
                              child: Text('Не назначен',
                                  style: TextStyle(
                                      color: Color(0xFF4A5070)))),
                          ..._operators.map((u) => DropdownMenuItem(
                                value: u.id,
                                child: Text(u.displayName),
                              )),
                        ],
                        onChanged: (v) => setState(() {
                          _assignedToId = v;
                          _assignedToName = _operators
                              .firstWhere((u) => u.id == v,
                                  orElse: () => _operators.first)
                              .displayName;
                        }),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _section(String title, IconData icon, Widget child) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: const Color(0xFF1A1D2E),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF252840))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 13, color: const Color(0xFF4A5070)),
                const SizedBox(width: 6),
                Text(title.toUpperCase(),
                    style: const TextStyle(
                        color: Color(0xFF4A5070),
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8)),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      );

  Widget _statusPill(TicketStatus s, Color color) => Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withOpacity(0.3))),
        child: Text(s.label,
            style: TextStyle(
                color: color,
                fontWeight: FontWeight.w700,
                fontSize: 11)),
      );

  Widget _priorityPill(TicketPriority p) {
    final c = AppColors.priorityColor(p);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
          color: c.withOpacity(0.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: c.withOpacity(0.3))),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(AppColors.priorityIcon(p), size: 10, color: c),
          const SizedBox(width: 4),
          Text(p.label,
              style: TextStyle(
                  color: c, fontWeight: FontWeight.w700, fontSize: 11)),
        ],
      ),
    );
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final updated = widget.ticket.copyWith(
      status: _status,
      priority: _priority,
      assignedToId: _assignedToId,
      assignedToName: _assignedToName,
    );
    final err = await context.read<TicketProvider>().updateTicket(updated);
    if (mounted) {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
              err ?? '✅ Сохранено')));
    }
  }
}
