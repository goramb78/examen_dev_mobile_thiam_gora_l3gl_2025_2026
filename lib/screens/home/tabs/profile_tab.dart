import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/project_provider.dart';
import '../../../providers/task_provider.dart';
import '../../auth/login_screen.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  String _formatDate(DateTime date) {
    const months = ['janvier','février','mars','avril','mai','juin',
      'juillet','août','septembre','octobre','novembre','décembre'];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  Future<void> _logout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Déconnexion'),
        content: const Text('Voulez-vous vraiment vous déconnecter ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler')),
          TextButton(onPressed: () => Navigator.pop(context, true),
              child: const Text('Déconnexion',
                  style: TextStyle(color: AppColors.error))),
        ],
      ),
    );
    //  Vérifier context.mounted après le await
    if (confirmed == true && context.mounted) {
      await context.read<AuthProvider>().logout();
      if (context.mounted) {
        Navigator.pushAndRemoveUntil(context,
            MaterialPageRoute(builder: (_) => const LoginScreen()),
                (_) => false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        context.read<AuthProvider>(),
        context.read<ProjectProvider>(),
        context.read<TaskProvider>(),
      ]),
      builder: (context, _) {
        final user            = context.read<AuthProvider>().currentUser;
        final projects        = context.read<ProjectProvider>().projects;
        final taskProv        = context.read<TaskProvider>();

        final todoCount       = taskProv.countByStatus('todo');
        final inProgressCount = taskProv.countByStatus('in_progress');
        final doneCount       = taskProv.countByStatus('done');

        final avatarLetter = (user?.name.isNotEmpty == true)
            ? user!.name[0].toUpperCase() : '?';

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const SizedBox(height: 16),

              // ── Avatar
              CircleAvatar(
                radius: 48, backgroundColor: AppColors.primary,
                child: Text(avatarLetter,
                    style: const TextStyle(fontSize: 40,
                        fontWeight: FontWeight.bold, color: Colors.white)),
              ),
              const SizedBox(height: 16),
              Text(user?.name ?? 'Utilisateur',
                  style: const TextStyle(fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary)),
              const SizedBox(height: 4),
              Text(user?.email ?? '',
                  style: const TextStyle(fontSize: 14,
                      color: AppColors.textSecondary)),
              const SizedBox(height: 8),

              // ── Date d'inscription
              if (user?.createdAt != null)
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.calendar_today_outlined,
                      size: 14, color: AppColors.textSecondary),
                  const SizedBox(width: 4),
                  Text('Membre depuis le ${_formatDate(user!.createdAt)}',
                      style: const TextStyle(fontSize: 13,
                          color: AppColors.textSecondary)),
                ]),
              const SizedBox(height: 28),

              // ── Statistiques ──────────────────────────────────
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Mes statistiques',
                    style: TextStyle(fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary)),
              ),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: _StatItem(label: 'Projets',
                    value: projects.length.toString(),
                    icon: Icons.folder, color: AppColors.primary)),
                const SizedBox(width: 12),
                Expanded(child: _StatItem(label: 'À faire',
                    value: todoCount.toString(),
                    icon: Icons.radio_button_unchecked,
                    color: AppColors.textSecondary)),
              ]),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: _StatItem(label: 'En cours',
                    value: inProgressCount.toString(),
                    icon: Icons.timelapse, color: AppColors.warning)),
                const SizedBox(width: 12),
                Expanded(child: _StatItem(label: 'Terminées',
                    value: doneCount.toString(),
                    icon: Icons.check_circle, color: AppColors.success)),
              ]),
              const SizedBox(height: 28),

              // ── Bouton déconnexion
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _logout(context),
                  style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.error),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12))),
                  icon: const Icon(Icons.logout, color: AppColors.error),
                  label: const Text('Se déconnecter',
                      style: TextStyle(color: AppColors.error,
                          fontWeight: FontWeight.w600, fontSize: 16)),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _StatItem({required this.label, required this.value,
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
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
              color: color.withAlpha(30),
              borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value, style: TextStyle(fontSize: 20,
              fontWeight: FontWeight.bold, color: color)),
          Text(label, style: const TextStyle(fontSize: 12,
              color: AppColors.textSecondary)),
        ]),
      ]),
    );
  }
}
