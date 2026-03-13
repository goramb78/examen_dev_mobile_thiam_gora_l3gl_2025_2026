import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/task.dart';
import '../../../providers/task_provider.dart';
import '../../../widgets/common/custom_button.dart';
import '../../../widgets/common/custom_text_field.dart';

class TaskFormScreen extends StatefulWidget {
  final String projectId;
  final Task? task; // null = création, non-null = modification

  const TaskFormScreen({super.key, required this.projectId, this.task});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey   = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl  = TextEditingController();

  String _status   = 'todo';
  String _priority = 'medium';
  DateTime? _dueDate;
  bool _isLoading  = false;

  bool get _isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _titleCtrl.text = widget.task!.title;
      _descCtrl.text  = widget.task!.description;
      _status         = widget.task!.status;
      _priority       = widget.task!.priority;
      _dueDate        = widget.task!.dueDate;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final provider = context.read<TaskProvider>();

    try {
      if (_isEditing) {
        // updateTask() prend un objet Task
        final updated = widget.task!.copyWith(
          title:       _titleCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          status:      _status,
          priority:    _priority,
          dueDate:     _dueDate,
        );
        await provider.updateTask(updated);
      } else {
        // createTask() prend des paramètres nommés
        await provider.createTask(
          projectId:   widget.projectId,
          title:       _titleCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          status:      _status,
          priority:    _priority,
          dueDate:     _dueDate,
        );
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Erreur : $e'),
          backgroundColor: AppColors.error,
        ));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteTask() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Supprimer la tâche'),
        content: const Text('Voulez-vous vraiment supprimer cette tâche ?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Supprimer',
                  style: TextStyle(color: AppColors.error))),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await context.read<TaskProvider>().deleteTask(widget.task!.id);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text(
          _isEditing ? 'Modifier la tâche' : 'Nouvelle tâche',
          style: const TextStyle(
              color: AppColors.textPrimary, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete, color: AppColors.error),
              onPressed: _deleteTask,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── Titre
              CustomTextField(
                label: 'Titre de la tâche',
                controller: _titleCtrl,
                hint: 'Ex : Créer le modèle de données',
                prefixIcon: Icons.task_outlined,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Titre requis';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // ── Description
              CustomTextField(
                label: 'Description',
                controller: _descCtrl,
                hint: 'Décrivez la tâche (optionnel)',
                maxLines: 3,
                prefixIcon: Icons.description_outlined,
              ),
              const SizedBox(height: 24),

              // ── Sélecteur Statut
              const Text('Statut',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary)),
              const SizedBox(height: 12),
              Row(children: [
                _SelectorChip(
                  label: 'À faire',
                  value: 'todo',
                  selected: _status,
                  color: AppColors.textSecondary,
                  onTap: () => setState(() => _status = 'todo'),
                ),
                const SizedBox(width: 8),
                _SelectorChip(
                  label: 'En cours',
                  value: 'in_progress',
                  selected: _status,
                  color: AppColors.warning,
                  onTap: () => setState(() => _status = 'in_progress'),
                ),
                const SizedBox(width: 8),
                _SelectorChip(
                  label: 'Terminée',
                  value: 'done',
                  selected: _status,
                  color: AppColors.success,
                  onTap: () => setState(() => _status = 'done'),
                ),
              ]),
              const SizedBox(height: 24),

              // ── Sélecteur Priorité
              const Text('Priorité',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary)),
              const SizedBox(height: 12),
              Row(children: [
                _SelectorChip(
                  label: 'Haute',
                  value: 'high',
                  selected: _priority,
                  color: AppColors.error,
                  onTap: () => setState(() => _priority = 'high'),
                ),
                const SizedBox(width: 8),
                _SelectorChip(
                  label: 'Moyenne',
                  value: 'medium',
                  selected: _priority,
                  color: AppColors.warning,
                  onTap: () => setState(() => _priority = 'medium'),
                ),
                const SizedBox(width: 8),
                _SelectorChip(
                  label: 'Basse',
                  value: 'low',
                  selected: _priority,
                  color: AppColors.success,
                  onTap: () => setState(() => _priority = 'low'),
                ),
              ]),
              const SizedBox(height: 24),

              // ── Date d'échéance
              const Text('Date d\'échéance',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary)),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: _pickDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: AppColors.textSecondary.withAlpha(80)),
                  ),
                  child: Row(children: [
                    const Icon(Icons.calendar_today_outlined,
                        size: 18, color: AppColors.primary),
                    const SizedBox(width: 12),
                    Text(
                      _dueDate == null
                          ? 'Sélectionner une date (optionnel)'
                          : '${_dueDate!.day}/${_dueDate!.month}/${_dueDate!.year}',
                      style: TextStyle(
                        fontSize: 14,
                        color: _dueDate == null
                            ? AppColors.textSecondary
                            : AppColors.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    if (_dueDate != null)
                      GestureDetector(
                        onTap: () => setState(() => _dueDate = null),
                        child: const Icon(Icons.close,
                            size: 18, color: AppColors.textSecondary),
                      ),
                  ]),
                ),
              ),
              const SizedBox(height: 32),

              // ── Bouton soumettre
              CustomButton(
                text: _isEditing ? 'Modifier' : 'Créer la tâche',
                onPressed: _submit,
                isLoading: _isLoading,
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Widget interne : chip de sélection animé
class _SelectorChip extends StatelessWidget {
  final String label;
  final String value;
  final String selected;
  final Color color;
  final VoidCallback onTap;

  const _SelectorChip({
    required this.label,
    required this.value,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = selected == value;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? color : Colors.transparent,
            border: Border.all(
                color: isSelected ? color : AppColors.textSecondary),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
