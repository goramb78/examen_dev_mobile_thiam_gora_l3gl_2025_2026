import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/project_provider.dart';
import '../../../providers/task_provider.dart';
import '../../../widgets/common/project_card.dart';
import '../../projects/project_detail_screen.dart';

class DashboardTab extends StatefulWidget {
  const DashboardTab({super.key});

  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> {

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    if (!mounted) return;
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;
    await context.read<ProjectProvider>().loadProjects(user.id);
  }

  String _greeting(String name) {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Bonjour, $name ';
    if (hour < 18) return 'Bon après-midi, $name ';
    return 'Bonsoir, $name ';
  }

  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthProvider>().currentUser;

    return RefreshIndicator(
      onRefresh: _refresh,
      color: AppColors.primary,
      child: ListenableBuilder(
        listenable: Listenable.merge([
          context.read<ProjectProvider>(),
          context.read<TaskProvider>(),
        ]),
        builder: (context, _) {
          final projectProvider = context.read<ProjectProvider>();
          final taskProvider    = context.read<TaskProvider>();
          final projects        = projectProvider.projects;

          final todoCount       = taskProvider.countByStatus('todo');
          final inProgressCount = taskProvider.countByStatus('in_progress');
          final doneCount       = taskProvider.countByStatus('done');

          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // Message de bienvenue
                Text(
                  _greeting(user?.name ?? 'Utilisateur'),
                  style: const TextStyle(fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary),
                ),
                const SizedBox(height: 4),
                const Text('Voici un aperçu de vos activités',
                    style: TextStyle(fontSize: 14,
                        color: AppColors.textSecondary)),
                const SizedBox(height: 24),

                //  Statistiques
                const Text('Statistiques',
                    style: TextStyle(fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary)),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2, shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12, mainAxisSpacing: 12,
                  childAspectRatio: 1.4,
                  children: [
                    _StatCard(label: 'Projets',
                        value: projects.length.toString(),
                        icon: Icons.folder,
                        color: AppColors.primary),
                    _StatCard(label: 'À faire',
                        value: todoCount.toString(),
                        icon: Icons.radio_button_unchecked,
                        color: AppColors.textSecondary),
                    _StatCard(label: 'En cours',
                        value: inProgressCount.toString(),
                        icon: Icons.timelapse,
                        color: AppColors.warning),
                    _StatCard(label: 'Terminées',
                        value: doneCount.toString(),
                        icon: Icons.check_circle,
                        color: AppColors.success),
                  ],
                ),
                const SizedBox(height: 24),

                // ── Projets récents
                const Text('Projets récents',
                    style: TextStyle(fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary)),
                const SizedBox(height: 12),

                if (projectProvider.isLoading)
                  const Center(child: CircularProgressIndicator(
                      color: AppColors.primary))
                else if (projects.isEmpty)
                  const _EmptyState(
                    icon: Icons.folder_open,
                    message: 'Aucun projet pour l\'instant.\nCréez votre premier projet !',
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: projects.length > 5 ? 5 : projects.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final project = projects[index];
                      return ProjectCard(
                        project: project,
                        onTap: () => Navigator.push(context,
                          MaterialPageRoute(
                            builder: (_) => ProjectDetailScreen(
                                project: project),
                          ),
                        ).then((_) => _refresh()),
                        onEdit: () {},
                        onDelete: () {},
                      );
                    },
                  ),
                const SizedBox(height: 80),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({required this.label, required this.value,
    required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(10),
            blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 24),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(value, style: TextStyle(fontSize: 24,
                fontWeight: FontWeight.bold, color: color)),
            Text(label, style: const TextStyle(fontSize: 12,
                color: AppColors.textSecondary)),
          ]),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  const _EmptyState({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(children: [
          Icon(icon, size: 64, color: AppColors.textSecondary),
          const SizedBox(height: 16),
          Text(message, textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14,
                  color: AppColors.textSecondary)),
        ]),
      ),
    );
  }
}
