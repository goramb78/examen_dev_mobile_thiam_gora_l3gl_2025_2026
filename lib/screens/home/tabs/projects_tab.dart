import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/project_provider.dart';
import '../../../widgets/common/project_card.dart';
import '../../projects/project_form_screen.dart';
import '../../projects/project_detail_screen.dart';

class ProjectsTab extends StatefulWidget {
  const ProjectsTab({super.key});

  @override
  State<ProjectsTab> createState() => _ProjectsTabState();
}

class _ProjectsTabState extends State<ProjectsTab> {

  @override
  void initState() {
    super.initState();
    _loadProjects();
  }

  Future<void> _loadProjects() async {
    if (!mounted) return;
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;
    await context.read<ProjectProvider>().loadProjects(user.id);
  }

  Future<void> _confirmDelete(String projectId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Supprimer le projet'),
        content: const Text(
            'Cette action supprimera aussi toutes les tâches associées. Continuer ?'),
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
      await context.read<ProjectProvider>().deleteProject(projectId);
    }
  }

  void _goToCreateProject() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProjectFormScreen()),
    ).then((_) => _loadProjects());
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: context.read<ProjectProvider>(),
      builder: (context, _) {
        final provider = context.read<ProjectProvider>();
        final projects = provider.projects;

        if (provider.isLoading) {
          return const Center(
              child: CircularProgressIndicator(color: AppColors.primary));
        }

        if (projects.isEmpty) {
          return _EmptyProjects(onCreateTap: _goToCreateProject);
        }

        return RefreshIndicator(
          onRefresh: _loadProjects,
          color: AppColors.primary,
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: projects.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final project = projects[index];
              return ProjectCard(
                project: project,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProjectDetailScreen(project: project),
                  ),
                ).then((_) => _loadProjects()),
                onEdit: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProjectFormScreen(project: project),
                  ),
                ).then((_) => _loadProjects()),
                onDelete: () => _confirmDelete(project.id),
              );
            },
          ),
        );
      },
    );
  }
}

class _EmptyProjects extends StatelessWidget {
  final VoidCallback onCreateTap;
  const _EmptyProjects({required this.onCreateTap});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.folder_open_outlined,
                size: 80, color: AppColors.textSecondary),
            const SizedBox(height: 16),
            const Text('Aucun projet pour l\'instant',
                style: TextStyle(fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            const Text(
                'Créez votre premier projet\npour commencer à organiser vos tâches.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14,
                    color: AppColors.textSecondary)),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onCreateTap,
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24, vertical: 12)),
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text('Créer un projet',
                  style: TextStyle(color: Colors.white, fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}
