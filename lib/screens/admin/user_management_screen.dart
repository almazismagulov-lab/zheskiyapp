// =============================================================
// screens/admin/user_management_screen.dart
// =============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/app_user.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_provider.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});
  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserProvider>().loadUsers();
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentId =
        context.watch<AuthProvider>().currentUser?.id ?? '';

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
        title: const Text('Пользователи',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
      ),
      body: Consumer<UserProvider>(
        builder: (context, up, _) {
          if (up.isLoading) {
            return const Center(
                child: CircularProgressIndicator(
                    color: Color(0xFF7C6FF7)));
          }
          if (up.users.isEmpty) {
            return const Center(
                child: Text('Нет пользователей',
                    style: TextStyle(color: Color(0xFF4A5070))));
          }
          return RefreshIndicator(
            onRefresh: () => up.loadUsers(),
            color: const Color(0xFF7C6FF7),
            backgroundColor: const Color(0xFF1A1D2E),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: up.users.length,
              itemBuilder: (ctx, i) {
                final user = up.users[i];
                final isMe = user.id == currentId;
                return _UserCard(
                  user: user,
                  isMe: isMe,
                  onRoleChange: isMe
                      ? null
                      : (role) => _changeRole(ctx, up, user, role),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> _changeRole(
    BuildContext ctx,
    UserProvider up,
    AppUser user,
    UserRole newRole,
  ) async {
    final err = await up.changeRole(user.id, newRole);
    if (ctx.mounted) {
      ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
          content: Text(err ??
              'Роль изменена: ${user.displayName} → ${newRole.label}')));
    }
  }
}

class _UserCard extends StatelessWidget {
  final AppUser user;
  final bool isMe;
  final void Function(UserRole)? onRoleChange;

  const _UserCard({
    required this.user,
    required this.isMe,
    this.onRoleChange,
  });

  @override
  Widget build(BuildContext context) {
    final roleColor = _roleColor(user.role);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1D2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isMe
              ? const Color(0xFF7C6FF7).withOpacity(0.4)
              : const Color(0xFF252840),
        ),
      ),
      child: Row(
        children: [
          // Аватар
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: roleColor.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                user.displayName.substring(0, 1).toUpperCase(),
                style: TextStyle(
                    color: roleColor,
                    fontSize: 18,
                    fontWeight: FontWeight.w800),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Инфо
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        user.displayName,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 14),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isMe) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF7C6FF7).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text('Вы',
                            style: TextStyle(
                                color: Color(0xFF7C6FF7),
                                fontSize: 10,
                                fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ],
                ),
                Text(user.email,
                    style: const TextStyle(
                        color: Color(0xFF4A5070), fontSize: 11),
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Dropdown роли
          if (onRoleChange != null)
            DropdownButton<UserRole>(
              value: user.role,
              dropdownColor: const Color(0xFF1A1D2E),
              underline: const SizedBox.shrink(),
              style: TextStyle(
                  color: roleColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 12),
              items: UserRole.values.map((r) {
                final c = _roleColor(r);
                return DropdownMenuItem(
                  value: r,
                  child: Text(r.label,
                      style: TextStyle(
                          color: c,
                          fontWeight: FontWeight.w600,
                          fontSize: 12)),
                );
              }).toList(),
              onChanged: (v) {
                if (v != null && v != user.role) onRoleChange!(v);
              },
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: roleColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: roleColor.withOpacity(0.3)),
              ),
              child: Text(user.role.label,
                  style: TextStyle(
                      color: roleColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w700)),
            ),
        ],
      ),
    );
  }

  static Color _roleColor(UserRole r) {
    switch (r) {
      case UserRole.admin:    return const Color(0xFFFF6B6B);
      case UserRole.operator: return const Color(0xFFFFB347);
      case UserRole.user:     return const Color(0xFF7C6FF7);
    }
  }
}
