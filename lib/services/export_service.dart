// =============================================================
// services/export_service.dart
// Экспорт заявок в CSV файл с возможностью поделиться
// =============================================================

import 'dart:io';
import 'package:csv/csv.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/ticket.dart';

class ExportService {
  ExportService._();
  static final ExportService instance = ExportService._();

  Future<void> exportTicketsToCsv(List<Ticket> tickets) async {
    final rows = <List<dynamic>>[
      // Заголовок
      ['ID', 'Заголовок', 'Описание', 'Статус', 'Приоритет',
       'Создал', 'Исполнитель', 'Дата создания', 'Дата обновления'],
    ];

    final fmt = DateFormat('dd.MM.yyyy HH:mm');

    for (final t in tickets) {
      rows.add([
        t.id ?? '',
        t.title,
        t.description,
        t.status.label,
        t.priority.label,
        t.createdByName ?? '',
        t.assignedToName ?? '',
        fmt.format(t.createdAt),
        t.updatedAt != null ? fmt.format(t.updatedAt!) : '',
      ]);
    }

    final csv = const ListToCsvConverter().convert(rows);
    final dir = await getTemporaryDirectory();
    final fileName =
        'helpdesk_${DateFormat('yyyyMMdd_HHmm').format(DateTime.now())}.csv';
    final file = File('${dir.path}/$fileName');
    await file.writeAsString('\uFEFF$csv'); // BOM для корректного открытия в Excel

    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'text/csv')],
      subject: 'Экспорт заявок HelpDesk',
    );
  }
}
