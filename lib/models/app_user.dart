// =============================================================
// models/app_user.dart
// Модель пользователя с ролью
// =============================================================

enum UserRole {
  user('user', 'Пользователь'),
  operator('operator', 'Оператор'),
  admin('admin', 'Администратор');

  const UserRole(this.value, this.label);
  final String value;
  final String label;

  static UserRole fromString(String v) =>
      UserRole.values.firstWhere((e) => e.value == v, orElse: () => UserRole.user);
}

class AppUser {
  final String id;
  final String email;
  final String fullName;
  final UserRole role;
  final DateTime createdAt;

  const AppUser({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    required this.createdAt,
  });

  factory AppUser.fromMap(Map<String, dynamic> map) => AppUser(
        id: map['id'] as String,
        email: map['email'] as String,
        fullName: (map['full_name'] as String?) ?? '',
        role: UserRole.fromString((map['role'] as String?) ?? 'user'),
        createdAt: DateTime.parse(map['created_at'] as String),
      );

  AppUser copyWith({String? fullName, UserRole? role}) => AppUser(
        id: id,
        email: email,
        fullName: fullName ?? this.fullName,
        role: role ?? this.role,
        createdAt: createdAt,
      );

  /// Проверки роли
  bool get isAdmin => role == UserRole.admin;
  bool get isOperator => role == UserRole.operator || role == UserRole.admin;
  bool get isUser => role == UserRole.user;

  String get displayName => fullName.isNotEmpty ? fullName : email.split('@').first;
}
