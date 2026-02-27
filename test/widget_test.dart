// test/widget_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:mini_helpdesk/models/ticket.dart';
import 'package:mini_helpdesk/models/app_user.dart';

void main() {
  // Тест модели Ticket
  test('Ticket создаётся с дефолтным статусом newTicket', () {
    final ticket = Ticket(
      title: 'Тестовая заявка',
      description: 'Описание',
      createdAt: DateTime.now(),
    );
    expect(ticket.status, TicketStatus.newTicket);
    expect(ticket.priority, TicketPriority.medium);
  });

  // Тест смены статуса через copyWith
  test('copyWith корректно меняет статус', () {
    final ticket = Ticket(
      title: 'Заявка',
      description: 'Описание',
      createdAt: DateTime.now(),
    );
    final updated = ticket.copyWith(status: TicketStatus.done);
    expect(updated.status, TicketStatus.done);
    expect(updated.title, 'Заявка'); // остальные поля не изменились
  });

  // Тест модели пользователя
  test('UserRole.fromString корректно парсит роли', () {
    expect(UserRole.fromString('admin'),    UserRole.admin);
    expect(UserRole.fromString('operator'), UserRole.operator);
    expect(UserRole.fromString('user'),     UserRole.user);
    expect(UserRole.fromString('unknown'),  UserRole.user); // дефолт
  });

  // Тест прав доступа
  test('isOperator возвращает true для admin и operator', () {
    final admin = AppUser(
      id: '1', email: 'a@a.com', fullName: 'Admin',
      role: UserRole.admin, createdAt: DateTime.now(),
    );
    final operator = AppUser(
      id: '2', email: 'b@b.com', fullName: 'Op',
      role: UserRole.operator, createdAt: DateTime.now(),
    );
    final user = AppUser(
      id: '3', email: 'c@c.com', fullName: 'User',
      role: UserRole.user, createdAt: DateTime.now(),
    );
    expect(admin.isOperator,    true);
    expect(operator.isOperator, true);
    expect(user.isOperator,     false);
  });
}