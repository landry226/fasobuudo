import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/models/user_model.dart';
import '../../core/models/juridiction_model.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/juridiction_provider.dart';
import '../../widgets/app_button.dart';
import '../avocat/avocat_home_screen.dart';
import '../juridiction/juridiction_home_screen.dart';

class RegisterScreen extends StatefulWidget {
  final UserRole role;
  const RegisterScreen({super.key, required this.role});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomCtrl = TextEditingController();
  final _prenomCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _telCtrl = TextEditingController();
  final _matriculeCtrl = TextEditingController();
  final _pwdCtrl = TextEditingController();
  final _confirmPwdCtrl = TextEditingController();
  bool _obscure = true;
  JuridictionModel? _selectedJuridiction;

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    if (_pwdCtrl.text != _confirmPwdCtrl.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Les mots de passe ne correspondent pas'),
          backgroundColor: AppColors.secondary,
        ),
      );
      return;
    }
    if (widget.role == UserRole.greffier && _selectedJuridiction == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner votre juridiction'),
          backgroundColor: AppColors.secondary,
        ),
      );
      return;
    }

    final auth = context.read<AuthProvider>();
    final ok = await auth.register(
      nom: _nomCtrl.text.trim(),
      prenom: _prenomCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      telephone: _telCtrl.text.trim(),
      matricule: _matriculeCtrl.text.trim(),
      role: widget.role,
      juridictionId: _selectedJuridiction?.id,
      password: _pwdCtrl.text,
    );

    if (!mounted) return;
    if (ok) {
      Widget screen = widget.role == UserRole.avocat
          ? const AvocatHomeScreen()
          : const JuridictionHomeScreen();
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => screen),
        (_) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.error ?? 'Erreur d\'inscription'),
          backgroundColor: AppColors.secondary,
        ),
      );
    }
  }

  @override
  void dispose() {
    _nomCtrl.dispose();
    _prenomCtrl.dispose();
    _emailCtrl.dispose();
    _telCtrl.dispose();
    _matriculeCtrl.dispose();
    _pwdCtrl.dispose();
    _confirmPwdCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final juridictions = context.watch<JuridictionProvider>().actives;

    return Scaffold(
      appBar: AppBar(
        title: Text('Inscription — ${widget.role == UserRole.avocat ? 'Avocat' : 'Greffier'}'),
      ),
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Info
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: AppColors.primary, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        widget.role == UserRole.avocat
                            ? 'Votre numéro de matricule du Barreau est requis pour l\'inscription.'
                            : 'Votre numéro matricule de greffier et votre juridiction sont requis.',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              _label('Nom de famille'),
              _field(_nomCtrl, 'Votre nom de famille', Icons.person_outline,
                  validator: _required),
              const SizedBox(height: 16),

              _label('Prénom(s)'),
              _field(_prenomCtrl, 'Vos prénoms', Icons.person,
                  validator: _required),
              const SizedBox(height: 16),

              _label('Email professionnel'),
              _field(_emailCtrl, 'prenom.nom@domaine.bf', Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                if (v == null || v.isEmpty) return 'Champ requis';
                if (!v.contains('@')) return 'Email invalide';
                return null;
              }),
              const SizedBox(height: 16),

              _label('Téléphone'),
              _field(_telCtrl, '+226 XX XX XX XX', Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: _required),
              const SizedBox(height: 16),

              _label(widget.role == UserRole.avocat
                  ? 'N° Matricule du Barreau'
                  : 'N° Matricule Greffier'),
              _field(
                _matriculeCtrl,
                widget.role == UserRole.avocat
                    ? 'Numéro de matricule du Barreau'
                    : 'Numéro de matricule Greffier',
                Icons.badge_outlined,
                validator: _required,
              ),
              const SizedBox(height: 16),

              // Juridiction (pour greffier)
              if (widget.role == UserRole.greffier) ...[
                _label('Juridiction rattachée'),
                DropdownButtonFormField<JuridictionModel>(
                  value: _selectedJuridiction,
                  hint: const Text('Sélectionner une juridiction'),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.account_balance),
                  ),
                  items: juridictions
                      .map(
                        (j) => DropdownMenuItem(
                          value: j,
                          child: Text(
                            j.nom,
                            style: const TextStyle(fontSize: 13),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (j) =>
                      setState(() => _selectedJuridiction = j),
                  validator: (v) =>
                      v == null ? 'Veuillez choisir une juridiction' : null,
                ),
                const SizedBox(height: 16),
              ],

              _label('Mot de passe'),
              TextFormField(
                controller: _pwdCtrl,
                obscureText: _obscure,
                decoration: InputDecoration(
                  hintText: '8 caractères minimum',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(_obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Champ requis';
                  if (v.length < 6) return 'Minimum 6 caractères';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              _label('Confirmer le mot de passe'),
              TextFormField(
                controller: _confirmPwdCtrl,
                obscureText: _obscure,
                decoration: const InputDecoration(
                  hintText: 'Répétez le mot de passe',
                  prefixIcon: Icon(Icons.lock_outline),
                ),
                validator: _required,
              ),
              const SizedBox(height: 32),

              AppButton(
                label: 'Créer mon compte',
                onPressed: _register,
                isLoading: auth.isLoading,
                icon: const Icon(Icons.person_add, size: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController ctrl,
    String hint,
    IconData icon, {
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon),
      ),
      validator: validator,
    );
  }

  String? _required(String? v) =>
      (v == null || v.isEmpty) ? 'Champ requis' : null;
}
