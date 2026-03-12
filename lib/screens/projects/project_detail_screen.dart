import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/project.dart';
import '../../../providers/project_provider.dart';
import '../../../providers/task_provider.dart';
import '../../../widgets/common/task_card.dart';
import '../tasks/task_form_screen.dart';
import 'project_form_screen.dart';

class ProjectDetailScreen extends StatefulWidget {
  final Project project;
  const ProjectDetailScreen({super.key, required this.project});

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> {
  late Project _project;

  @override
  void initState() {
    super.initState();
    _project = widget.project;
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    await context.read<TaskProvider>().loadTasks(_project.id);
  }

  Future<void> _deleteProject() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Supprimer le projet'),
        content: const Text(
            'Cette action supprimera aussi toutes les tâches. Continuer ?'),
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
      await context.read<ProjectProvider>().deleteProject(_project.id);
      await context.read<TaskProvider>().loadTasks(_project.id);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: _project.color,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(_project.name,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.white),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => ProjectFormScreen(project: _project)),
            ).then((_) {
              final updated =
              context.read<ProjectProvider>().getById(_project.id);
              if (updated != null) setState(() => _project = updated);
              _loadTasks();
            }),
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.white),
            onPressed: _deleteProject,
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: context.read<TaskProvider>(),
        builder: (context, _) {
          final taskProvider = context.read<TaskProvider>();
          final tasks = taskProvider.tasks;

          final todoCount = taskProvider.countByStatus('todo');
          final inProgressCount = taskProvider.countByStatus('in_progress');
          final doneCount = taskProvider.countByStatus('done');

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── En-tête coloré
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _project.color.withAlpha(30),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _project.color.withAlpha(80)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_project.description.isNotEmpty)
                        Text(_project.description,
                            style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.textSecondary)),
                      const SizedBox(height: 8),
                      Row(children: [
                        const Icon(Icons.calendar_today_outlined,
                            size: 14, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Text(
                          'Créé le ${_project.createdAt.day}/${_project.createdAt.month}/${_project.createdAt.year}',
                          style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary),
                        ),
                      ]),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // ── Statistiques des tâches
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _StatusChip(label: 'À faire : $todoCount',
                        color: AppColors.textSecondary),
                    _StatusChip(label: 'En cours : $inProgressCount',
                        color: AppColors.warning),
                    _StatusChip(label: 'Terminées : $doneCount',
                        color: AppColors.success),
                  ],
                ),
                const SizedBox(height: 24),

                // ── Liste des tâches
                const Text('Tâches',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary)),
                const SizedBox(height: 12),

                if (taskProvider.isLoading)
                  const Center(child: CircularProgressIndicator(
                      color: AppColors.primary))
                else if (tasks.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(children: [
                        const Icon(Icons.checklist_outlined,
                            size: 64, color: AppColors.textSecondary),
                        const SizedBox(height: 12),
                        const Text('Aucune tâche pour ce projet',
                            style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 14)),
                      ]),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: tasks.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      return TaskCard(
                        task: task,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => TaskFormScreen(
                                projectId: _project.id, task: task),
                          ),
                        ).then((_) => _loadTasks()),
                      );
                    },
                  ),
                const SizedBox(height: 80),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => TaskFormScreen(projectId: _project.id)),
        ).then((_) => _loadTasks()),
        backgroundColor: _project.color,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final Color color;
  const _StatusChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(80)),
      ),
      child: Text(label,
          style: TextStyle(
              fontSize: 12, fontWeight: FontWeight.w600, color: color)),
    );
  }
}
