import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../models/task.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback? onTap;
  final VoidCallback? onStatusChanged;

  const TaskCard({
    super.key,
    required this.task,
    this.onTap,
    this.onStatusChanged,
  });

  // ── Couleur selon le statut
  Color get _statusColor {
    switch (task.status) {
      case 'in_progress': return AppColors.statusInProgress;
      case 'done':        return AppColors.statusDone;
      default:            return AppColors.statusTodo; //
    }
  }

  // ── Texte selon le statut
  String get _statusLabel {
    switch (task.status) {
      case 'in_progress': return 'En cours';
      case 'done':        return 'Terminée';
      default:            return 'À faire';
    }
  }

  // ── Couleur selon la priorité
  Color get _priorityColor {
    switch (task.priority) {
      case 'high':   return AppColors.priorityHigh;
      case 'medium': return AppColors.priorityMedium;
      default:       return AppColors.priorityLow; // 'low'
    }
  }

  // ── Icône selon la priorité
  IconData get _priorityIcon {
    switch (task.priority) {
      case 'high':   return Icons.keyboard_double_arrow_up;
      case 'medium': return Icons.drag_handle;
      default:       return Icons.keyboard_double_arrow_down;
    }
  }

  // ── Texte selon la priorité
  String get _priorityLabel {
    switch (task.priority) {
      case 'high':   return 'Haute';
      case 'medium': return 'Moyenne';
      default:       return 'Basse';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      elevation: 1,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── Ligne 1 : statut et  priorité
              Row(
                children: [
                  // Badge statut
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _statusColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _statusLabel,
                      style: TextStyle(
                        color: _statusColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Spacer(),

                  // Indicateur priorité
                  Icon(_priorityIcon, color: _priorityColor, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    _priorityLabel,
                    style: TextStyle(
                      color: _priorityColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // ── Ligne 2 : titre
              Text(
                task.title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: task.status == 'done'
                      ? AppColors.textSecondary
                      : AppColors.textPrimary,
                  // Texte barré si tâche terminée
                  decoration: task.status == 'done'
                      ? TextDecoration.lineThrough
                      : null,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

              // ── Ligne 3 : description
              if (task.description.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  task.description,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],

              // Ligne 4 : date d'échéance
              if (task.dueDate != null) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 13,
                      color: _isOverdue
                          ? AppColors.error
                          : AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _formatDate(task.dueDate!),
                      style: TextStyle(
                        fontSize: 12,
                        color: _isOverdue
                            ? AppColors.error
                            : AppColors.textSecondary,
                        fontWeight: _isOverdue
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ),
                    if (_isOverdue) ...[
                      const SizedBox(width: 4),
                      const Text(
                        'En retard',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ── Helpers

  // Vérifie si la tâche est en retard
  bool get _isOverdue =>
      task.dueDate != null &&
          task.dueDate!.isBefore(DateTime.now()) &&
          task.status != 'done';

  // Formate la date en "12 Jan 2025"
  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Jun',
      'Jul', 'Aoû', 'Sep', 'Oct', 'Nov', 'Déc',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}