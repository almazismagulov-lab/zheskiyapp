// =============================================================
// widgets/ticket_card.dart
// =============================================================

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/ticket.dart';

class AppColors {
  static Color statusColor(TicketStatus s) {
    switch (s) {
      case TicketStatus.newTicket:  return const Color(0xFF7C6FF7);
      case TicketStatus.inProgress: return const Color(0xFFFFB347);
      case TicketStatus.done:       return const Color(0xFF4ECDC4);
    }
  }

  static IconData statusIcon(TicketStatus s) {
    switch (s) {
      case TicketStatus.newTicket:  return Icons.fiber_new_rounded;
      case TicketStatus.inProgress: return Icons.autorenew_rounded;
      case TicketStatus.done:       return Icons.check_circle_rounded;
    }
  }

  static Color priorityColor(TicketPriority p) {
    switch (p) {
      case TicketPriority.low:    return const Color(0xFF4ECDC4);
      case TicketPriority.medium: return const Color(0xFFFFB347);
      case TicketPriority.high:   return const Color(0xFFFF6B6B);
    }
  }

  static IconData priorityIcon(TicketPriority p) {
    switch (p) {
      case TicketPriority.low:    return Icons.arrow_downward_rounded;
      case TicketPriority.medium: return Icons.remove_rounded;
      case TicketPriority.high:   return Icons.arrow_upward_rounded;
    }
  }
}

class TicketCard extends StatefulWidget {
  final Ticket ticket;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  const TicketCard({
    super.key,
    required this.ticket,
    required this.onTap,
    this.onDelete,
  });

  @override
  State<TicketCard> createState() => _TicketCardState();
}

class _TicketCardState extends State<TicketCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 120),
        reverseDuration: const Duration(milliseconds: 200));
    _scale = Tween<double>(begin: 1.0, end: 0.97)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sc = AppColors.statusColor(widget.ticket.status);
    final pc = AppColors.priorityColor(widget.ticket.priority);

    return ScaleTransition(
      scale: _scale,
      child: GestureDetector(
        onTapDown: (_) => _ctrl.forward(),
        onTapUp: (_) {
          _ctrl.reverse();
          widget.onTap();
        },
        onTapCancel: () => _ctrl.reverse(),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1A1D2E),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF252840)),
            boxShadow: [
              BoxShadow(
                  color: sc.withOpacity(0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 4)),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Статус-иконка
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: sc.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(AppColors.statusIcon(widget.ticket.status),
                      color: sc, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              widget.ticket.title,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          // ID
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                                color: const Color(0xFF252840),
                                borderRadius: BorderRadius.circular(6)),
                            child: Text('#${widget.ticket.id}',
                                style: const TextStyle(
                                    color: Color(0xFF4A5070),
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.ticket.description,
                        style: const TextStyle(
                            color: Color(0xFF8890B5),
                            fontSize: 12,
                            height: 1.4),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          // Статус
                          _badge(
                              widget.ticket.status.label, sc, Icons.circle, 6),
                          const SizedBox(width: 6),
                          // Приоритет
                          _badge(widget.ticket.priority.label, pc,
                              AppColors.priorityIcon(widget.ticket.priority),
                              12),
                          const Spacer(),
                          // Исполнитель
                          if (widget.ticket.assignedToName != null)
                            Row(
                              children: [
                                const Icon(Icons.person_rounded,
                                    size: 11,
                                    color: Color(0xFF4ECDC4)),
                                const SizedBox(width: 3),
                                Text(
                                  widget.ticket.assignedToName!,
                                  style: const TextStyle(
                                      color: Color(0xFF4ECDC4),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500),
                                ),
                                const SizedBox(width: 6),
                              ],
                            ),
                          // Дата
                          Text(
                            DateFormat('dd.MM.yy')
                                .format(widget.ticket.createdAt),
                            style: TextStyle(
                                fontSize: 10,
                                color: Colors.white.withOpacity(0.28)),
                          ),
                          if (widget.onDelete != null) ...[
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: widget.onDelete,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFF6B6B).withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Icon(Icons.delete_outline_rounded,
                                    size: 13, color: Color(0xFFFF6B6B)),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _badge(String label, Color color, IconData icon, double iconSize) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: iconSize, color: color),
            const SizedBox(width: 4),
            Text(label,
                style: TextStyle(
                    color: color,
                    fontSize: 10,
                    fontWeight: FontWeight.w700)),
          ],
        ),
      );
}
