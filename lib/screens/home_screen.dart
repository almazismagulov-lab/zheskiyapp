// =============================================================
// screens/home_screen.dart
// Главный экран — адаптируется под роль пользователя
// =============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/ticket.dart';
import '../providers/auth_provider.dart';
import '../providers/ticket_provider.dart';
import '../widgets/ticket_card.dart';
import 'create_ticket_screen.dart';
import 'ticket_detail_screen.dart';
import 'admin/admin_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fabCtrl;

  @override
  void initState() {
    super.initState();
    _fabCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final auth = context.read<AuthProvider>();
      if (auth.currentUser != null) {
        await context.read<TicketProvider>().loadTickets(auth.currentUser!);
      }
      _fabCtrl.forward();
    });
  }

  @override
  void dispose() {
    _fabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFF0F1120),
      body: RefreshIndicator(
        onRefresh: () async {
          if (user != null) {
            await context.read<TicketProvider>().loadTickets(user);
          }
        },
        color: const Color(0xFF7C6FF7),
        backgroundColor: const Color(0xFF1A1D2E),
        child: CustomScrollView(
          slivers: [
            _appBar(context, auth),
            SliverToBoxAdapter(child: _statsRow()),
            SliverToBoxAdapter(child: _filterBar()),
            _ticketList(context, auth),
          ],
        ),
      ),
      floatingActionButton: ScaleTransition(
        scale: CurvedAnimation(parent: _fabCtrl, curve: Curves.elasticOut),
        child: FloatingActionButton.extended(
          onPressed: () => _openCreate(context),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Новая заявка',
              style: TextStyle(fontWeight: FontWeight.w600)),
        ),
      ),
    );
  }

  // ── AppBar ─────────────────────────────────────────────────
  Widget _appBar(BuildContext context, AuthProvider auth) {
    final user = auth.currentUser;
    return SliverAppBar(
      expandedHeight: 130,
      pinned: true,
      backgroundColor: const Color(0xFF0F1120),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1A1A3E), Color(0xFF0F1120)]),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 16, 0),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [Color(0xFF7C6FF7), Color(0xFF4ECDC4)]),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.support_agent_rounded,
                        color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('HelpDesk',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w800)),
                        if (user != null)
                          Row(
                            children: [
                              _roleBadge(user.role.label),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  user.displayName,
                                  style: TextStyle(
                                      color: Colors.white.withOpacity(0.45),
                                      fontSize: 12),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                  // Кнопка в админ-панель (только для admin)
                  if (auth.isAdmin)
                    IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF7C6FF7).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: const Color(0xFF7C6FF7).withOpacity(0.4)),
                        ),
                        child: const Icon(Icons.admin_panel_settings_rounded,
                            color: Color(0xFF7C6FF7), size: 18),
                      ),
                      onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const AdminScreen())),
                    ),
                  // Выход
                  IconButton(
                    icon: const Icon(Icons.logout_rounded,
                        color: Color(0xFF4A5070), size: 20),
                    onPressed: () => _confirmSignOut(context),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _roleBadge(String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFF7C6FF7).withOpacity(0.15),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
              color: const Color(0xFF7C6FF7).withOpacity(0.3)),
        ),
        child: Text(label,
            style: const TextStyle(
                color: Color(0xFF7C6FF7),
                fontSize: 10,
                fontWeight: FontWeight.w700)),
      );

  // ── Stats ──────────────────────────────────────────────────
  Widget _statsRow() => Consumer<TicketProvider>(
        builder: (_, p, __) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Row(
            children: [
              _statCard('Всего', p.totalCount, const Color(0xFF7C6FF7),
                  Icons.inbox_rounded),
              const SizedBox(width: 8),
              _statCard('Новые', p.countByStatus(TicketStatus.newTicket),
                  const Color(0xFF7C6FF7), Icons.fiber_new_rounded),
              const SizedBox(width: 8),
              _statCard('В работе', p.countByStatus(TicketStatus.inProgress),
                  const Color(0xFFFFB347), Icons.autorenew_rounded),
              const SizedBox(width: 8),
              _statCard('Готово', p.countByStatus(TicketStatus.done),
                  const Color(0xFF4ECDC4), Icons.check_circle_rounded),
            ],
          ),
        ),
      );

  Widget _statCard(String label, int count, Color color, IconData icon) =>
      Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1D2E),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withOpacity(0.18)),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(height: 3),
              Text('$count',
                  style: TextStyle(
                      color: color,
                      fontSize: 18,
                      fontWeight: FontWeight.w800)),
              Text(label,
                  style: const TextStyle(
                      color: Color(0xFF4A5070),
                      fontSize: 9,
                      fontWeight: FontWeight.w500),
                  textAlign: TextAlign.center),
            ],
          ),
        ),
      );

  // ── Filter Bar ─────────────────────────────────────────────
  Widget _filterBar() => Consumer<TicketProvider>(
        builder: (_, p, __) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _pill('Все', p.statusFilter == null,
                    () => p.setStatusFilter(null),
                    const Color(0xFF7C6FF7)),
                ...TicketStatus.values.map((s) => _pill(
                    s.label,
                    p.statusFilter == s,
                    () => p.setStatusFilter(s),
                    AppColors.statusColor(s))),
              ],
            ),
          ),
        ),
      );

  Widget _pill(String label, bool sel, VoidCallback onTap, Color color) =>
      Padding(
        padding: const EdgeInsets.only(right: 8),
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: sel
                  ? color.withOpacity(0.18)
                  : const Color(0xFF1A1D2E),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                  color: sel ? color : const Color(0xFF2E3250),
                  width: sel ? 1.5 : 1),
            ),
            child: Text(label,
                style: TextStyle(
                    color: sel ? color : const Color(0xFF8890B5),
                    fontWeight:
                        sel ? FontWeight.w700 : FontWeight.normal,
                    fontSize: 12)),
          ),
        ),
      );

  // ── Ticket List ────────────────────────────────────────────
  Widget _ticketList(BuildContext context, AuthProvider auth) {
    return Consumer<TicketProvider>(
      builder: (_, p, __) {
        if (p.isLoading) {
          return const SliverFillRemaining(
              child: Center(
                  child: CircularProgressIndicator(
                      color: Color(0xFF7C6FF7))));
        }
        if (p.tickets.isEmpty) {
          return SliverFillRemaining(
              child: _emptyState(p.statusFilter != null));
        }
        return SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
          sliver: SliverList.builder(
            itemCount: p.tickets.length,
            itemBuilder: (ctx, i) {
              final t = p.tickets[i];
              return _AnimItem(
                key: ValueKey(t.id),
                index: i,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: TicketCard(
                    ticket: t,
                    onTap: () => Navigator.push(
                      ctx,
                      MaterialPageRoute(
                          builder: (_) => TicketDetailScreen(ticket: t)),
                    ),
                    onDelete: auth.isAdmin
                        ? () => _confirmDelete(ctx, p, t)
                        : null,
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _emptyState(bool hasFilter) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(hasFilter ? Icons.filter_list_off_rounded : Icons.inbox_rounded,
                size: 56, color: const Color(0xFF3A3F60)),
            const SizedBox(height: 12),
            Text(
                hasFilter
                    ? 'Нет заявок с таким статусом'
                    : 'Заявок пока нет',
                style: const TextStyle(
                    color: Color(0xFF6B7280),
                    fontSize: 15,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      );

  void _openCreate(BuildContext ctx) => Navigator.push(
        ctx,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const CreateTicketScreen(),
          transitionsBuilder: (_, a, __, child) => SlideTransition(
            position: Tween<Offset>(
                    begin: const Offset(0, 1), end: Offset.zero)
                .animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
            child: child,
          ),
          transitionDuration: const Duration(milliseconds: 350),
        ),
      );

  Future<void> _confirmDelete(
      BuildContext ctx, TicketProvider p, Ticket t) async {
    final ok = await showModalBottomSheet<bool>(
      context: ctx,
      backgroundColor: const Color(0xFF1A1D2E),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(4))),
            const SizedBox(height: 20),
            const Icon(Icons.delete_rounded,
                color: Color(0xFFFF6B6B), size: 36),
            const SizedBox(height: 12),
            const Text('Удалить заявку?',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(t.title,
                style: const TextStyle(
                    color: Color(0xFF8890B5), fontSize: 13)),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                    child: OutlinedButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFF2E3250)),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 13)),
                  child: const Text('Отмена',
                      style: TextStyle(color: Colors.white70)),
                )),
                const SizedBox(width: 12),
                Expanded(
                    child: FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFFF6B6B),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 13)),
                  child: const Text('Удалить'),
                )),
              ],
            ),
          ],
        ),
      ),
    );
    if (ok == true && t.id != null) await p.deleteTicket(t.id!);
  }

  Future<void> _confirmSignOut(BuildContext ctx) async {
    final ok = await showDialog<bool>(
      context: ctx,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A1D2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Выйти из аккаунта?',
            style: TextStyle(color: Colors.white)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Отмена')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Выйти')),
        ],
      ),
    );
    if (ok == true && ctx.mounted) await ctx.read<AuthProvider>().signOut();
  }
}

// Анимированный элемент списка
class _AnimItem extends StatefulWidget {
  final int index;
  final Widget child;
  const _AnimItem({super.key, required this.index, required this.child});

  @override
  State<_AnimItem> createState() => _AnimItemState();
}

class _AnimItemState extends State<_AnimItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 380));
    _fade = CurvedAnimation(parent: _c, curve: Curves.easeOut);
    _slide = Tween<Offset>(
            begin: const Offset(0, 0.12), end: Offset.zero)
        .animate(CurvedAnimation(parent: _c, curve: Curves.easeOutCubic));
    Future.delayed(Duration(milliseconds: widget.index * 55),
        () { if (mounted) _c.forward(); });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: _fade,
        child: SlideTransition(position: _slide, child: widget.child),
      );
}
