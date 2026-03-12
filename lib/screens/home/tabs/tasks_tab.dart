import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../providers/project_provider.dart';
import '../../../providers/task_provider.dart';
import '../../../widgets/common/task_card.dart';
import '../../tasks/task_detail_screen.dart';

class TasksTab extends StatefulWidget {
  const TasksTab({super.key});

  @override
  State<TasksTab> createState() => _TasksTabState();
}

class _TasksTabState extends State<TasksTab> {

  @override
  void initState() {
    super.initState();
    _loadAllTasks();
  }

  Future<void> _loadAllTasks() async {
    final projects = context.read<ProjectProvider>().projects;
    final taskProvider = context.read<TaskProvider>();
    for (final project in projects) {
      await taskProvider.loadTasks(project.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: context.read<TaskProvider>(),
      builder: (context, _) {
        final taskProvider = context.read<TaskProvider>();
        final tasks = taskProvider.tasks;

        return Column(
          children: [
            // ── Barre de filtres
            Container(
              color: AppColors.surface,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  // Filtre statut —  String au lieu d'enum
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(children: [
                      _Chip(label: 'Tous',
                          selected: taskProvider.statusFilter == null,
                          onTap: () => taskProvider.setStatusFilter(null)),
                      const SizedBox(width: 8),
                      _Chip(label: 'À faire',
                          selected: taskProvider.statusFilter == 'todo',
                          onTap: () => taskProvider.setStatusFilter('todo'),
                          color: AppColors.textSecondary),
                      const SizedBox(width: 8),
                      _Chip(label: 'En cours',
                          selected: taskProvider.statusFilter == 'in_progress',
                          onTap: () => taskProvider.setStatusFilter('in_progress'),
                          color: AppColors.warning),
                      const SizedBox(width: 8),
                      _Chip(label: 'Terminée',
                          selected: taskProvider.statusFilter == 'done',
                          onTap: () => taskProvider.setStatusFilter('done'),
                          color: AppColors.success),
                    ]),
                  ),
                  const SizedBox(height: 8),
                  // Filtre priorité —  String au lieu d'enum
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(children: [
                      _Chip(label: 'Toutes priorités',
                          selected: taskProvider.priorityFilter == null,
                          onTap: () => taskProvider.setPriorityFilter(null)),
                      const SizedBox(width: 8),
                      _Chip(label: 'Haute',
                          selected: taskProvider.priorityFilter == 'high',
                          onTap: () => taskProvider.setPriorityFilter('high'),
                          color: AppColors.error),
                      const SizedBox(width: 8),
                      _Chip(label: 'Moyenne',
                          selected: taskProvider.priorityFilter == 'medium',
                          onTap: () => taskProvider.setPriorityFilter('medium'),
                          color: AppColors.warning),
                      const SizedBox(width: 8),
                      _Chip(label: 'Basse',
                          selected: taskProvider.priorityFilter == 'low',
                          onTap: () => taskProvider.setPriorityFilter('low'),
                          color: AppColors.success),
                    ]),
                  ),
                ],
              ),
            ),

            // ── Liste des tâches
            Expanded(
              child: taskProvider.isLoading
                  ? const Center(child: CircularProgressIndicator(
                  color: AppColors.primary))
                  : tasks.isEmpty
                  ? _EmptyTasks(
                hasFilters: taskProvider.statusFilter != null ||
                    taskProvider.priorityFilter != null,
                onClearFilters: taskProvider.clearFilters,
              )
                  : RefreshIndicator(
                onRefresh: _loadAllTasks,
                color: AppColors.primary,
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: tasks.length,
                  separatorBuilder: (_, __) =>
                  const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final task = tasks[index];
                    return TaskCard(
                      task: task,
                      onTap: () => Navigator.push(context,
                        MaterialPageRoute(
                          builder: (_) => TaskDetailScreen(task: task),
                        ),
                      ).then((_) => _loadAllTasks()),
                    );
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? color;
  const _Chip({required this.label, required this.selected,
    required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    final activeColor = color ?? AppColors.primary;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? activeColor : Colors.transparent,
          border: Border.all(
              color: selected ? activeColor : AppColors.textSecondary),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label, style: TextStyle(fontSize: 12,
            fontWeight: FontWeight.w500,
            color: selected ? Colors.white : AppColors.textSecondary)),
      ),
    );
  }
}

class _EmptyTasks extends StatelessWidget {
  final bool hasFilters;
  final VoidCallback onClearFilters;
  const _EmptyTasks({required this.hasFilters, required this.onClearFilters});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.checklist_outlined, size: 80,
                color: AppColors.textSecondary),
            const SizedBox(height: 16),
            Text(hasFilters ? 'Aucune tâche pour ces filtres'
                : 'Aucune tâche pour l\'instant',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            Text(hasFilters ? 'Modifiez vos filtres.'
                : 'Ajoutez des tâches depuis un projet.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14,
                    color: AppColors.textSecondary)),
            if (hasFilters) ...[
              const SizedBox(height: 16),
              TextButton.icon(
                  onPressed: onClearFilters,
                  icon: const Icon(Icons.clear, color: AppColors.primary),
                  label: const Text('Effacer les filtres',
                      style: TextStyle(color: AppColors.primary))),
            ],
          ],
        ),
      ),
    );
  }
}
