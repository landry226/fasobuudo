import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants/app_colors.dart';
import '../../core/models/requete_model.dart';
import '../../core/models/juridiction_model.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/requete_provider.dart';
import '../../core/providers/juridiction_provider.dart';
import '../../core/services/data_service.dart';
import '../../core/services/storage_service.dart';
import '../../widgets/app_button.dart';

class NouvelleRequeteScreen extends StatefulWidget {
  const NouvelleRequeteScreen({super.key});

  @override
  State<NouvelleRequeteScreen> createState() =>
      _NouvelleRequeteScreenState();
}

class _NouvelleRequeteScreenState extends State<NouvelleRequeteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pageCtrl = PageController();
  int _currentPage = 0;

  // Étape 1 : Juridiction
  OrdreJuridictionnel? _ordre;
  DegreeJuridiction? _degree;
  JuridictionModel? _juridiction;

  // Étape 2 : Compétences et procédure
  final List<CompetenceType> _competences = [];
  final _procedureCtrl = TextEditingController();

  // Étape 3 : Requête
  final _titreCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String? _documentPath;
  String? _documentNom;

  // Upload
  bool _isUploading = false;
  double _uploadProgress = 0.0;
  final _storageService = StorageService();

  List<JuridictionModel> get _juridictionsFiltrees {
    final all = context.read<JuridictionProvider>().actives;
    if (_ordre == null) return [];
    final filtered = all.where((j) => j.ordre == _ordre);
    if (_degree == null) return filtered.toList();
    return filtered.where((j) => j.degree == _degree).toList();
  }

  Future<void> _pickDocument() async {
    // Afficher le choix entre caméra et fichier
    final choice = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Ajouter le document de requête',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.camera_alt, color: AppColors.primary),
              ),
              title: const Text('Scanner avec la caméra',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: const Text('Photographier le document officiel'),
              onTap: () => Navigator.pop(_, 'camera'),
            ),
            const Divider(),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.statusEnCours.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.folder_open,
                    color: AppColors.statusEnCours),
              ),
              title: const Text('Choisir un fichier',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: const Text('PDF, image ou document Word'),
              onTap: () => Navigator.pop(_, 'file'),
            ),
          ],
        ),
      ),
    );

    if (choice == null || !mounted) return;

    try {
      if (choice == 'camera') {
        final picker = ImagePicker();
        final photo = await picker.pickImage(
          source: ImageSource.camera,
          imageQuality: 85,
          maxWidth: 2048,
          maxHeight: 2048,
        );
        if (photo != null && mounted) {
          setState(() {
            _documentPath = photo.path;
            _documentNom =
                'scan_requete_${DateTime.now().millisecondsSinceEpoch}.jpg';
          });
        }
      } else {
        final result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'docx'],
        );
        if (result != null && result.files.isNotEmpty && mounted) {
          setState(() {
            _documentPath = result.files.single.path;
            _documentNom = result.files.single.name;
          });
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible d\'accéder au document')),
        );
      }
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_juridiction == null) {
      _showError('Veuillez sélectionner une juridiction');
      return;
    }
    if (_competences.isEmpty) {
      _showError('Sélectionnez au moins une compétence');
      return;
    }

    final user = context.read<AuthProvider>().currentUser!;
    final requeteId = DataService.generateId();

    // Upload du document si sélectionné
    String? documentUrl;
    if (_documentPath != null && _documentNom != null) {
      setState(() {
        _isUploading = true;
        _uploadProgress = 0.0;
      });
      try {
        documentUrl = await _storageService.uploadDocument(
          uid: user.id,
          requeteId: requeteId,
          file: File(_documentPath!),
          fileName: _documentNom!,
          onProgress: (p) {
            if (mounted) setState(() => _uploadProgress = p);
          },
        );
      } catch (e) {
        if (mounted) {
          setState(() => _isUploading = false);
          _showError('Erreur lors de l\'upload du document');
        }
        return;
      }
      if (mounted) setState(() => _isUploading = false);
    }

    if (!mounted) return;

    final requete = RequeteModel(
      id: requeteId,
      avocatId: user.id,
      avocatNom: user.fullName,
      avocatMatricule: user.matricule,
      avocatEmail: user.email,
      titre: _titreCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      documentPath: _documentPath,
      documentNom: _documentNom,
      documentUrl: documentUrl,
      juridictionId: _juridiction!.id,
      juridictionNom: _juridiction!.nom,
      ordre: _ordre!,
      degree: _degree!,
      competences: _competences,
      procedureApplicable: _procedureCtrl.text.trim(),
      dateDepot: DateTime.now(),
      numeroReference: DataService.generateNumeroReference(),
    );

    final ok = await context.read<RequeteProvider>().soumettreRequete(requete);
    if (!mounted) return;

    if (ok) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: AppColors.statusApprouvee),
              SizedBox(width: 8),
              Text('Requête soumise !'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Votre requête a été soumise avec succès.'),
              const SizedBox(height: 8),
              Text(
                'Référence: ${requete.numeroReference}',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Vous serez notifié lorsque la juridiction traitera votre dossier.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context, true);
              },
              child: const Text('Fermer'),
            ),
          ],
        ),
      );
    } else {
      _showError('Erreur lors de la soumission');
    }
  }

  bool _isImageFile(String? nom) {
    final ext = nom?.split('.').last.toLowerCase() ?? '';
    return ['jpg', 'jpeg', 'png', 'gif', 'webp'].contains(ext);
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.secondary,
      ),
    );
  }

  void _nextPage() {
    if (_currentPage == 0) {
      if (_ordre == null || _degree == null) {
        _showError('Veuillez sélectionner un ordre et un degré');
        return;
      }
      if (_juridictionsFiltrees.isEmpty) {
        _showError(
            'Aucune juridiction disponible pour cet ordre/degré. Contactez l\'administrateur.');
        return;
      }
      if (_juridiction == null) {
        _showError('Veuillez sélectionner une juridiction');
        return;
      }
    }
    if (_currentPage < 2) {
      _pageCtrl.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _prevPage() {
    if (_currentPage > 0) {
      _pageCtrl.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    _procedureCtrl.dispose();
    _titreCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RequeteProvider>();
    final isBusy = _isUploading || provider.isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouvelle Requête'),
      ),
      backgroundColor: AppColors.background,
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            // Indicateur d'étapes
            _StepIndicator(currentStep: _currentPage),

            // Barre de progression upload
            if (_isUploading)
              Column(
                children: [
                  LinearProgressIndicator(
                    value: _uploadProgress,
                    backgroundColor: AppColors.surfaceVariant,
                    valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                    minHeight: 4,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Envoi du document...',
                          style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary),
                        ),
                        Text(
                          '${(_uploadProgress * 100).toInt()}%',
                          style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

            // Contenu
            Expanded(
              child: PageView(
                controller: _pageCtrl,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (i) => setState(() => _currentPage = i),
                children: [
                  _buildEtape1(),
                  _buildEtape2(),
                  _buildEtape3(),
                ],
              ),
            ),

            // Boutons navigation
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  if (_currentPage > 0)
                    Expanded(
                      child: AppButton(
                        label: 'Précédent',
                        onPressed: isBusy ? null : _prevPage,
                        outlined: true,
                      ),
                    ),
                  if (_currentPage > 0) const SizedBox(width: 12),
                  Expanded(
                    child: _currentPage == 2
                        ? AppButton(
                            label: _isUploading
                                ? 'Envoi du document...'
                                : 'Soumettre',
                            onPressed: isBusy ? null : _submit,
                            isLoading: provider.isLoading,
                            icon: const Icon(Icons.send, size: 18),
                          )
                        : AppButton(
                            label: 'Suivant',
                            onPressed: _nextPage,
                            icon: const Icon(Icons.arrow_forward, size: 18),
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Étape 1 : Choisir la juridiction ─────────────────────────────────────
  Widget _buildEtape1() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Ordre juridictionnel'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: OrdreJuridictionnel.values.map((ordre) {
              final selected = _ordre == ordre;
              final color = _ordreColor(ordre);
              return GestureDetector(
                onTap: () => setState(() {
                  _ordre = ordre;
                  _juridiction = null;
                }),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: selected
                        ? color
                        : color.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected ? color : color.withOpacity(0.3),
                      width: selected ? 2 : 1,
                    ),
                  ),
                  child: Text(
                    ordre.shortLabel,
                    style: TextStyle(
                      color: selected ? Colors.white : color,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),

          _sectionTitle('Degré de juridiction'),
          const SizedBox(height: 8),
          Row(
            children: DegreeJuridiction.values.map((deg) {
              final selected = _degree == deg;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() {
                      _degree = deg;
                      _juridiction = null;
                    }),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.primary
                            : AppColors.primary.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selected
                              ? AppColors.primary
                              : AppColors.primary.withOpacity(0.2),
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            deg == DegreeJuridiction.premierDegre
                                ? Icons.looks_one
                                : deg == DegreeJuridiction.secondDegre
                                    ? Icons.looks_two
                                    : Icons.looks_3,
                            color: selected
                                ? Colors.white
                                : AppColors.primary,
                            size: 20,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            deg.label,
                            style: TextStyle(
                              color: selected
                                  ? Colors.white
                                  : AppColors.primary,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),

          if (_ordre != null && _degree != null) ...[
            _sectionTitle('Juridiction cible'),
            const SizedBox(height: 8),
            if (_juridictionsFiltrees.isEmpty)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Aucune juridiction disponible pour cette sélection',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              )
            else
              ..._juridictionsFiltrees.map((j) {
                final selected = _juridiction?.id == j.id;
                return GestureDetector(
                  onTap: () => setState(() => _juridiction = j),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.primary.withOpacity(0.08)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selected
                            ? AppColors.primary
                            : const Color(0xFFDEE2E6),
                        width: selected ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.account_balance,
                          color: selected
                              ? AppColors.primary
                              : AppColors.textSecondary,
                          size: 22,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                j.nom,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                  color: selected
                                      ? AppColors.primary
                                      : AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                j.ville,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (selected)
                          const Icon(Icons.check_circle,
                              color: AppColors.primary, size: 20),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ],
      ),
    );
  }

  // ─── Étape 2 : Compétences et procédure ──────────────────────────────────
  Widget _buildEtape2() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Compétences (sélectionnez toutes celles applicables)'),
          const SizedBox(height: 12),
          ...CompetenceType.values.map((c) {
            final selected = _competences.contains(c);
            return CheckboxListTile(
              value: selected,
              onChanged: (v) {
                setState(() {
                  if (v == true) {
                    _competences.add(c);
                  } else {
                    _competences.remove(c);
                  }
                });
              },
              title: Text(_competenceLabel(c)),
              subtitle: Text(
                _competenceDesc(c),
                style: const TextStyle(fontSize: 12),
              ),
              activeColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              tileColor: selected
                  ? AppColors.primary.withOpacity(0.05)
                  : Colors.white,
            );
          }),
          const SizedBox(height: 24),

          _sectionTitle('Procédure applicable'),
          const SizedBox(height: 8),
          TextFormField(
            controller: _procedureCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText:
                  'Ex: Procédure civile ordinaire, Référé d\'urgence...',
              prefixIcon: Icon(Icons.description_outlined),
            ),
            validator: (v) =>
                (v == null || v.isEmpty) ? 'Ce champ est requis' : null,
          ),
        ],
      ),
    );
  }

  // ─── Étape 3 : Détails de la requête ─────────────────────────────────────
  Widget _buildEtape3() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Titre de la requête'),
          const SizedBox(height: 8),
          TextFormField(
            controller: _titreCtrl,
            decoration: const InputDecoration(
              hintText: 'Ex: Demande en résolution de contrat...',
              prefixIcon: Icon(Icons.title),
            ),
            validator: (v) =>
                (v == null || v.isEmpty) ? 'Le titre est requis' : null,
          ),
          const SizedBox(height: 16),

          _sectionTitle('Description / Exposé des faits'),
          const SizedBox(height: 8),
          TextFormField(
            controller: _descCtrl,
            maxLines: 6,
            decoration: const InputDecoration(
              hintText:
                  'Exposez brièvement les faits et l\'objet de la requête...',
            ),
            validator: (v) =>
                (v == null || v.isEmpty) ? 'La description est requise' : null,
          ),
          const SizedBox(height: 20),

          _sectionTitle('Document officiel (scan requis)'),
          const SizedBox(height: 8),
          // Prévisualisation image si photo prise avec la caméra
          if (_documentPath != null && _isImageFile(_documentNom)) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                children: [
                  Image.file(
                    File(_documentPath!),
                    width: double.infinity,
                    height: 200,
                    fit: BoxFit.cover,
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () => setState(() {
                        _documentPath = null;
                        _documentNom = null;
                      }),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: Colors.black54,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close,
                            color: Colors.white, size: 18),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 8,
                    left: 8,
                    child: GestureDetector(
                      onTap: _pickDocument,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.camera_alt,
                                color: Colors.white, size: 14),
                            SizedBox(width: 4),
                            Text('Reprendre',
                                style: TextStyle(
                                    color: Colors.white, fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _documentNom ?? '',
              style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500),
              textAlign: TextAlign.center,
            ),
          ] else
            GestureDetector(
              onTap: _pickDocument,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _documentPath != null
                        ? AppColors.primary
                        : const Color(0xFFDEE2E6),
                    width: _documentPath != null ? 2 : 1,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      _documentPath != null
                          ? Icons.check_circle
                          : Icons.cloud_upload_outlined,
                      size: 40,
                      color: _documentPath != null
                          ? AppColors.primary
                          : AppColors.textLight,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _documentPath != null
                          ? _documentNom ?? 'Document sélectionné'
                          : 'Appuyer pour scanner ou sélectionner',
                      style: TextStyle(
                        color: _documentPath != null
                            ? AppColors.primary
                            : AppColors.textSecondary,
                        fontWeight: _documentPath != null
                            ? FontWeight.w600
                            : FontWeight.normal,
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Caméra · PDF · JPG · PNG · DOCX',
                      style:
                          TextStyle(color: AppColors.textLight, fontSize: 11),
                    ),
                    if (_documentPath != null) ...[
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: () => setState(() {
                          _documentPath = null;
                          _documentNom = null;
                        }),
                        icon: const Icon(Icons.delete_outline, size: 16),
                        label: const Text('Supprimer'),
                        style: TextButton.styleFrom(
                            foregroundColor: AppColors.secondary),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),

          // Récapitulatif
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
              border:
                  Border.all(color: AppColors.primary.withOpacity(0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Récapitulatif',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 8),
                if (_juridiction != null)
                  _recapRow('Juridiction', _juridiction!.nom),
                if (_ordre != null)
                  _recapRow('Ordre', _ordre!.shortLabel),
                if (_degree != null)
                  _recapRow('Degré', _degree!.label),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 15,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _recapRow(String key, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Text(
            '$key: ',
            style: const TextStyle(
                color: AppColors.textSecondary, fontSize: 12),
          ),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Color _ordreColor(OrdreJuridictionnel ordre) {
    switch (ordre) {
      case OrdreJuridictionnel.civil:
        return AppColors.civil;
      case OrdreJuridictionnel.administratif:
        return AppColors.administratif;
      case OrdreJuridictionnel.commercial:
        return AppColors.commercial;
      case OrdreJuridictionnel.penal:
        return AppColors.penal;
      case OrdreJuridictionnel.constitutionnel:
        return AppColors.constitutionnel;
    }
  }

  String _competenceLabel(CompetenceType c) {
    switch (c) {
      case CompetenceType.territoriale:
        return 'Compétence Territoriale';
      case CompetenceType.materielle:
        return 'Compétence Matérielle';
      case CompetenceType.temporelle:
        return 'Compétence Temporelle';
      case CompetenceType.personnelle:
        return 'Compétence Personnelle';
    }
  }

  String _competenceDesc(CompetenceType c) {
    switch (c) {
      case CompetenceType.territoriale:
        return 'Lieu où le fait générateur s\'est produit';
      case CompetenceType.materielle:
        return 'Nature de l\'affaire correspondant à la compétence du tribunal';
      case CompetenceType.temporelle:
        return 'Respect des délais légaux de prescription';
      case CompetenceType.personnelle:
        return 'Compétence liée à la qualité des parties';
    }
  }
}

class _StepIndicator extends StatelessWidget {
  final int currentStep;
  const _StepIndicator({required this.currentStep});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: List.generate(3, (i) {
          final isActive = i == currentStep;
          final isDone = i < currentStep;
          final labels = ['Juridiction', 'Compétences', 'Requête'];

          return Expanded(
            child: Row(
              children: [
                Column(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: isDone
                            ? AppColors.statusApprouvee
                            : isActive
                                ? AppColors.primary
                                : AppColors.surfaceVariant,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isDone ? Icons.check : Icons.circle,
                        size: isDone ? 16 : 10,
                        color: (isActive || isDone)
                            ? Colors.white
                            : AppColors.textLight,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      labels[i],
                      style: TextStyle(
                        fontSize: 10,
                        color: isActive
                            ? AppColors.primary
                            : AppColors.textLight,
                        fontWeight: isActive
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
                if (i < 2)
                  Expanded(
                    child: Container(
                      height: 2,
                      margin: const EdgeInsets.only(bottom: 18),
                      color: i < currentStep
                          ? AppColors.statusApprouvee
                          : AppColors.surfaceVariant,
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
