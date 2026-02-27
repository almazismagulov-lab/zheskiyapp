// =============================================================
// screens/create_ticket_screen.dart
// =============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/ticket.dart';
import '../providers/auth_provider.dart';
import '../providers/ticket_provider.dart';
import '../widgets/ticket_card.dart';

class CreateTicketScreen extends StatefulWidget {
  const CreateTicketScreen({super.key});
  @override
  State<CreateTicketScreen> createState() => _CreateTicketScreenState();
}

class _CreateTicketScreenState extends State<CreateTicketScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  TicketPriority _priority = TicketPriority.medium;
  bool _loading = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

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
            child: const Icon(Icons.close_rounded,
                color: Colors.white70, size: 18),
          ),
        ),
        title: const Text('Новая заявка',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _fieldLabel('Заголовок', required: true),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleCtrl,
                style: const TextStyle(color: Colors.white),
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'Краткое описание проблемы',
                  prefixIcon: Icon(Icons.title_rounded,
                      color: Color(0xFF4A5070), size: 20),
                ),
                maxLength: 100,
                validator: (v) => v!.trim().isEmpty ? 'Обязательное поле' : null,
              ),
              const SizedBox(height: 16),
              _fieldLabel('Описание', required: true),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descCtrl,
                style: const TextStyle(color: Colors.white),
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'Подробно опишите проблему или задачу...',
                  prefixIcon: Padding(
                    padding: EdgeInsets.only(bottom: 80),
                    child: Icon(Icons.notes_rounded,
                        color: Color(0xFF4A5070), size: 20),
                  ),
                  alignLabelWithHint: true,
                ),
                maxLines: 5,
                maxLength: 1000,
                validator: (v) {
                  if (v!.trim().isEmpty) return 'Обязательное поле';
                  if (v.trim().length < 10) return 'Минимум 10 символов';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _fieldLabel('Приоритет'),
              const SizedBox(height: 10),
              Row(
                children: TicketPriority.values.map((p) {
                  final c = AppColors.priorityColor(p);
                  final sel = _priority == p;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                          right: p != TicketPriority.high ? 8 : 0),
                      child: GestureDetector(
                        onTap: () => setState(() => _priority = p),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                              vertical: 12),
                          decoration: BoxDecoration(
                            color: sel
                                ? c.withOpacity(0.15)
                                : const Color(0xFF1A1D2E),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: sel
                                    ? c
                                    : const Color(0xFF2E3250),
                                width: sel ? 1.5 : 1),
                          ),
                          child: Column(
                            children: [
                              Icon(AppColors.priorityIcon(p),
                                  color: sel
                                      ? c
                                      : const Color(0xFF4A5070),
                                  size: 18),
                              const SizedBox(height: 4),
                              Text(p.label,
                                  style: TextStyle(
                                      color: sel
                                          ? c
                                          : const Color(0xFF8890B5),
                                      fontSize: 12,
                                      fontWeight: sel
                                          ? FontWeight.w700
                                          : FontWeight.normal)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 32),
              // Submit
              Container(
                height: 52,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [Color(0xFF7C6FF7), Color(0xFF5A52D5)]),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                        color: const Color(0xFF7C6FF7).withOpacity(0.4),
                        blurRadius: 16,
                        offset: const Offset(0, 6))
                  ],
                ),
                child: FilledButton(
                  onPressed: _loading ? null : _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: _loading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.5, color: Colors.white))
                      : const Text('Создать заявку',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fieldLabel(String text, {bool required = false}) => Row(
        children: [
          Text(text,
              style: const TextStyle(
                  color: Color(0xFF8890B5),
                  fontSize: 13,
                  fontWeight: FontWeight.w600)),
          if (required)
            const Text(' *',
                style: TextStyle(color: Color(0xFF7C6FF7))),
        ],
      );

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;

    final err = await context.read<TicketProvider>().addTicket(
          title: _titleCtrl.text,
          description: _descCtrl.text,
          priority: _priority,
          createdById: user.id,
        );

    if (mounted) {
      setState(() => _loading = false);
      if (err == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('✅ Заявка создана')));
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(err)));
      }
    }
  }
}
