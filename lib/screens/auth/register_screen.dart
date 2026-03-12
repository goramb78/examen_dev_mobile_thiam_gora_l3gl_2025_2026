import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; //  CORRECTION : import manquant
import '../../core/constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/custom_text_field.dart';
import '../home/home_screen.dart'; // chemin correct

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  // ── Clé du formulaire
  final _formKey = GlobalKey<FormState>();

  // ── Contrôleurs
  final _nameCtrl            = TextEditingController();
  final _emailCtrl           = TextEditingController();
  final _passwordCtrl        = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();

  // ── Provider (récupéré depuis le contexte, pas instancié)
  late AuthProvider _authProvider;

  @override
  void initState() {
    super.initState();
    // Récupère l'instance partagée dans l'arbre des widgets
    _authProvider = context.read<AuthProvider>();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  // ── Inscription
  Future<void> _register() async {
    // Nettoyer l'erreur précédente avant une nouvelle tentative
    _authProvider.clearError();

    if (!_formKey.currentState!.validate()) return;

    final success = await _authProvider.register(
      _nameCtrl.text.trim(),
      _emailCtrl.text.trim(),
      _passwordCtrl.text,
    );

    if (!mounted) return;

    if (success) {
      //  Inscription réussie → aller à HomeScreen en vidant l'historique
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
            (_) => false,
      );
    } else {
      //  Erreur → SnackBar avec le message du provider
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_authProvider.error ?? 'Erreur lors de l\'inscription'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Titre
              const Text(
                'Créer un compte',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Rejoignez SunuTask dès aujourd\'hui',
                style: TextStyle(
                  fontSize: 15,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 32),

              // ── Formulaire
              Form(
                key: _formKey,
                child: Column(
                  children: [

                    // Champ nom
                    CustomTextField(
                      label: 'Nom complet',
                      controller: _nameCtrl,
                      hint: 'Ex : Amina Diop',
                      prefixIcon: Icons.person_outline,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Nom requis';
                        }
                        if (v.trim().length < 2) {
                          return 'Minimum 2 caractères';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Champ email
                    CustomTextField(
                      label: 'Email',
                      controller: _emailCtrl,
                      hint: 'votre@email.com',
                      prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Email requis';
                        }
                        if (!v.contains('@') || !v.contains('.')) {
                          return 'Format email invalide';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Champ mot de passe
                    CustomTextField(
                      label: 'Mot de passe',
                      controller: _passwordCtrl,
                      obscureText: true,
                      prefixIcon: Icons.lock_outline,
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return 'Mot de passe requis';
                        }
                        if (v.length < 6) {
                          return 'Minimum 6 caractères';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Confirmation mot de passe
                    CustomTextField(
                      label: 'Confirmer le mot de passe',
                      controller: _confirmPasswordCtrl,
                      obscureText: true,
                      prefixIcon: Icons.lock_outline,
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return 'Confirmation requise';
                        }
                        if (v != _passwordCtrl.text) {
                          return 'Les mots de passe ne correspondent pas';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 28),

                    // Bouton inscription avec état loading
                    ListenableBuilder(
                      listenable: _authProvider,
                      builder: (_, __) => CustomButton(
                        text: 'S\'inscrire',
                        onPressed: _register,
                        isLoading: _authProvider.isLoading,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ── Lien vers connexion
              Center(
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Déjà un compte ? Se connecter',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
