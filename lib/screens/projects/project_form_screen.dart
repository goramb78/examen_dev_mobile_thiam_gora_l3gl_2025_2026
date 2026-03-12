import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/project.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/project_provider.dart';
import '../../../widgets/common/custom_button.dart';
import '../../../widgets/common/custom_text_field.dart';
import '../../../widgets/common/project_card.dart';

class ProjectFormScreen extends StatefulWidget {
  final Project? project; // null = création, non-null = modification
  const ProjectFormScreen({super.key, this.project});

  @override
  State<ProjectFormScreen> createState() => _ProjectFormScreenState();
}

class _ProjectFormScreenState extends State<ProjectFormScreen> {
  final _formKey  = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  static const List<Color> _colors = [
    Color(0xFF6C63FF), Color(0xFF4CAF50), Color(0xFFF44336),
    Color(0xFF2196F3), Color(0xFFFF9800), Color(0xFF9C27B0),
    Color(0xFF00BCD4), Color(0xFFFF5722),
  ];

  Color _selectedColor = _colors[0];
  bool _isLoading = false;

  bool get _isEditing => widget.project != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _nameCtrl.text = widget.project!.name;
      _descCtrl.text = widget.project!.description;
      _selectedColor = widget.project!.color;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final provider = context.read<ProjectProvider>();
    // ✅ Récupérer userId depuis AuthProvider
    final userId = context.read<AuthProvider>().currentUser?.id ?? '';

    try {
      if (_isEditing) {
        final updated = widget.project!.copyWith(
          name:        _nameCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          color:       _selectedColor,
        );
        await provider.updateProject(updated);
      } else {
        // ✅ Passer userId à createProject()
        await provider.createProject(
          userId:      userId,
          name:        _nameCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          color:       _selectedColor,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface, elevation: 0,
        title: Text(_isEditing ? 'Modifier le projet' : 'Nouveau projet',
            style: const TextStyle(color: AppColors.textPrimary,
                fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── Nom ──────────────────────────────────────────
              CustomTextField(
                label: 'Nom du projet',
                controller: _nameCtrl,
                hint: 'Ex : Application mobile',
                prefixIcon: Icons.folder_outlined,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Nom requis';
                  if (v.trim().length < 3) return 'Minimum 3 caractères';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // ── Description ───────────────────────────────────
              CustomTextField(
                label: 'Description',
                controller: _descCtrl,
                hint: 'Décrivez votre projet (optionnel)',
                maxLines: 3,
                prefixIcon: Icons.description_outlined,
              ),
              const SizedBox(height: 24),

              // ── Sélecteur couleur ─────────────────────────────
              const Text('Couleur du projet',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12, runSpacing: 12,
                children: _colors.map((color) {
                  final isSelected = _selectedColor == color;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedColor = color),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        color: color, shape: BoxShape.circle,
                        border: isSelected
                            ? Border.all(color: Colors.black, width: 3)
                            : null,
                        boxShadow: isSelected ? [BoxShadow(
                            color: color.withAlpha(120), blurRadius: 8,
                            offset: const Offset(0, 2))] : null,
                      ),
                      child: isSelected
                          ? const Icon(Icons.check, color: Colors.white, size: 20)
                          : null,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 28),

              // ── Aperçu en temps réel ──────────────────────────
              const Text('Aperçu',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary)),
              const SizedBox(height: 12),
              ListenableBuilder(
                listenable: Listenable.merge([_nameCtrl, _descCtrl]),
                builder: (context, _) {
                  final preview = Project(
                    id:          'preview',
                    userId:      '', // ✅ userId requis même pour l'aperçu
                    name:        _nameCtrl.text.isEmpty
                        ? 'Nom du projet'
                        : _nameCtrl.text,
                    description: _descCtrl.text,
                    color:       _selectedColor,
                  );
                  return ProjectCard(
                    project: preview,
                    onTap: () {}, onEdit: () {}, onDelete: () {},
                  );
                },
              ),
              const SizedBox(height: 28),

              // ── Bouton soumettre ──────────────────────────────
              CustomButton(
                text: _isEditing ? 'Modifier' : 'Créer le projet',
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
