// =============================================================
// models/ticket.dart
// Модель заявки — расширенная версия с приоритетом и исполнителем
// =============================================================

enum TicketStatus {
  newTicket('newTicket', 'Новая'),
  inProgress('inProgress', 'В работе'),
  done('done', 'Выполнена');

  const TicketStatus(this.value, this.label);
  final String value;
  final String label;

  static TicketStatus fromString(String v) =>
      TicketStatus.values.firstWhere((e) => e.value == v,
          orElse: () => TicketStatus.newTicket);
}

enum TicketPriority {
  low('low', 'Низкий'),
  medium('medium', 'Средний'),
  high('high', 'Высокий');

  const TicketPriority(this.value, this.label);
  final String value;
  final String label;

  static TicketPriority fromString(String v) =>
      TicketPriority.values.firstWhere((e) => e.value == v,
          orElse: () => TicketPriority.medium);
}

class Ticket {
  final int? id;
  final String title;
  final String description;
  final TicketStatus status;
  final TicketPriority priority;
  final String? createdById;
  final String? createdByName;   // имя из JOIN с profiles
  final String? assignedToId;
  final String? assignedToName;  // имя исполнителя из JOIN
  final DateTime createdAt;
  final DateTime? updatedAt;

  const Ticket({
    this.id,
    required this.title,
    required this.description,
    this.status = TicketStatus.newTicket,
    this.priority = TicketPriority.medium,
    this.createdById,
    this.createdByName,
    this.assignedToId,
    this.assignedToName,
    required this.createdAt,
    this.updatedAt,
  });

  factory Ticket.fromMap(Map<String, dynamic> map) {
    // Supabase возвращает вложенные объекты для JOIN-ов
    final createdByProfile = map['created_by_profile'] as Map<String, dynamic>?;
    final assignedToProfile = map['assigned_to_profile'] as Map<String, dynamic>?;

    return Ticket(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: map['description'] as String,
      status: TicketStatus.fromString((map['status'] as String?) ?? 'newTicket'),
      priority: TicketPriority.fromString((map['priority'] as String?) ?? 'medium'),
      createdById: map['created_by'] as String?,
      createdByName: createdByProfile?['full_name'] as String? ??
          createdByProfile?['email'] as String?,
      assignedToId: map['assigned_to'] as String?,
      assignedToName: assignedToProfile?['full_name'] as String? ??
          assignedToProfile?['email'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toInsertMap() => {
        'title': title,
        'description': description,
        'status': status.value,
        'priority': priority.value,
        'created_by': createdById,
      };

  Map<String, dynamic> toUpdateMap() => {
        'status': status.value,
        'priority': priority.value,
        'assigned_to': assignedToId,
      };

  Ticket copyWith({
    TicketStatus? status,
    TicketPriority? priority,
    String? assignedToId,
    String? assignedToName,
  }) =>
      Ticket(
        id: id,
        title: title,
        description: description,
        status: status ?? this.status,
        priority: priority ?? this.priority,
        createdById: createdById,
        createdByName: createdByName,
        assignedToId: assignedToId ?? this.assignedToId,
        assignedToName: assignedToName ?? this.assignedToName,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
}
