import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/task.dart';
import '../../../providers/task_provider.dart';
import 'task_form_screen.dart';

class TaskDetailScreen extends StatefulWidget {
  final Task task;
  const TaskDetailScreen({super.key, required this.task});

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  late Task _task;

  @override
  void initState() {
    super.initState();
    _task = widget.task;
  }

  Future<void> _deleteTask() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Supprimer la tâche'),
        content: const Text('Voulez-vous vraiment supprimer cette tâche ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler')),
          TextButton(onPressed: () => Navigator.pop(context, true),
              child: const Text('Supprimer',
                  style: TextStyle(color: AppColors.error))),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await context.read<TaskProvider>().deleteTask(_task.id);
      if (mounted) Navigator.pop(context);
    }
  }

  Future<void> _changeStatus(String newStatus) async {
    await context.read<TaskProvider>().updateStatus(_task.id, newStatus);
    if (mounted) setState(() => _task = _task.copyWith(status: newStatus));
  }

  // ✅ Suppression de _statusColor et _statusLabel (non utilisées)

  Color _priorityColor(String priority) {
    switch (priority) {
      case 'high':   return AppColors.error;
      case 'medium': return AppColors.warning;
      default:       return AppColors.success;
    }
  }

  String _priorityLabel(String priority) {
    switch (priority) {
      case 'high':   return 'Haute';
      case 'medium': return 'Moyenne';
      default:       return 'Basse';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface, elevation: 0,
        title: const Text('Détails de la tâche',
            style: TextStyle(color: AppColors.textPrimary,
                fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: AppColors.primary),
            onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => TaskFormScreen(
                  projectId: _task.projectId, task: _task)),
            ).then((_) {
              // ✅ mounted check après async gap
              if (!mounted) return;
              final updated = context.read<TaskProvider>().tasks
                  .where((t) => t.id == _task.id)
                  .firstOrNull;
              if (updated != null) setState(() => _task = updated);
            }),
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: AppColors.error),
            onPressed: _deleteTask,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            //  Titre
            Text(_task.title,
                style: const TextStyle(fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 16),

            // Statut avec changement rapide
            const Text('Statut', style: TextStyle(fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Row(children: [
              _QuickStatus(label: 'À faire', value: 'todo',
                  current: _task.status, color: AppColors.textSecondary,
                  onTap: () => _changeStatus('todo')),
              const SizedBox(width: 8),
              _QuickStatus(label: 'En cours', value: 'in_progress',
                  current: _task.status, color: AppColors.warning,
                  onTap: () => _changeStatus('in_progress')),
              const SizedBox(width: 8),
              _QuickStatus(label: 'Terminée', value: 'done',
                  current: _task.status, color: AppColors.success,
                  onTap: () => _changeStatus('done')),
            ]),
            const SizedBox(height: 20),

            //  Priorité
            _InfoRow(
              icon: Icons.flag,
              label: 'Priorité',
              value: _priorityLabel(_task.priority),
              color: _priorityColor(_task.priority),
            ),
            const SizedBox(height: 12),

            // ── Date d'échéance ───────────────────────────────
            if (_task.dueDate != null) ...[
              _InfoRow(
                icon: Icons.calendar_today_outlined,
                label: 'Échéance',
                value: '${_task.dueDate!.day}/${_task.dueDate!.month}/${_task.dueDate!.year}',
                color: AppColors.primary,
              ),
              const SizedBox(height: 12),
            ],

            //  Description
            if (_task.description.isNotEmpty) ...[
              const Text('Description', style: TextStyle(fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary)),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(_task.description,
                    style: const TextStyle(fontSize: 14,
                        color: AppColors.textPrimary, height: 1.5)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _QuickStatus extends StatelessWidget {
  final String label;
  final String value;
  final String current;
  final Color color;
  final VoidCallback onTap;
  const _QuickStatus({required this.label, required this.value,
    required this.current, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isSelected = current == value;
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
          child: Text(label, textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : AppColors.textSecondary)),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _InfoRow({required this.icon, required this.label,
    required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Icon(icon, size: 18, color: color),
      const SizedBox(width: 8),
      Text('$label : ', style: const TextStyle(fontSize: 14,
          color: AppColors.textSecondary)),
      Text(value, style: TextStyle(fontSize: 14,
          fontWeight: FontWeight.w600, color: color)),
    ]);
  }
}
