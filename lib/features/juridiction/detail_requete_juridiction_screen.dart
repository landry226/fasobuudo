import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/models/requete_model.dart';
import '../../core/models/juridiction_model.dart';
import '../../core/providers/requete_provider.dart';
import '../../core/services/document_viewer_service.dart';
import '../../widgets/app_button.dart';
import '../../widgets/status_badge.dart';
import 'programmation_audience_screen.dart';

class DetailRequeteJuridictionScreen extends StatelessWidget {
  final RequeteModel requete;
  const DetailRequeteJuridictionScreen({super.key, required this.requete});

  Future<void> _valider(BuildContext context) async {
    final ctrl = TextEditingController();
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: AppColors.statusApprouvee),
              SizedBox(width: 8),
              Text('Valider la requête'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                  'Voulez-vous approuver cette requête ? Elle sera transmise pour programmation d\'audience.'),
              const SizedBox(height: 12),
              TextField(
                controller: ctrl,
                decoration: const InputDecoration(
                  hintText: 'Observations (optionnel)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Valider'),
            ),
          ],
        ),
      );
      if (confirmed == true && context.mounted) {
        final observations = ctrl.text;
        final ok = await context
            .read<RequeteProvider>()
            .validerRequete(requete.id, observations);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(ok
                  ? 'Requête validée avec succès'
                  : 'Erreur lors de la validation'),
              backgroundColor:
                  ok ? AppColors.statusApprouvee : AppColors.secondary,
            ),
          );
          if (ok) Navigator.pop(context);
        }
      }
    } finally {
      ctrl.dispose();
    }
  }

  Future<void> _rejeter(BuildContext context) async {
    final ctrl = TextEditingController();
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.cancel, color: AppColors.secondary),
              SizedBox(width: 8),
              Text('Rejeter la requête'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Veuillez indiquer le motif de rejet :'),
              const SizedBox(height: 10),
              TextField(
                controller: ctrl,
                decoration: const InputDecoration(
                  hintText: 'Motif du rejet (obligatoire)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () {
                if (ctrl.text.trim().isEmpty) return;
                Navigator.pop(context, true);
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secondary),
              child: const Text('Rejeter'),
            ),
          ],
        ),
      );
      if (confirmed == true && context.mounted) {
        final motif = ctrl.text;
        final ok = await context
            .read<RequeteProvider>()
            .rejeterRequete(requete.id, motif);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  ok ? 'Requête rejetée' : 'Erreur lors du rejet'),
              backgroundColor:
                  ok ? AppColors.statusRejetee : AppColors.secondary,
            ),
          );
          if (ok) Navigator.pop(context);
        }
      }
    } finally {
      ctrl.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('dd/MM/yyyy à HH:mm', 'fr_FR');
    final canMettreEnCours = requete.statut == RequeteStatut.enAttente;
    final canValidate = requete.statut == RequeteStatut.enAttente ||
        requete.statut == RequeteStatut.enCours;
    final canProgrammer = requete.statut == RequeteStatut.approuvee;
    final canCloturer = requete.statut == RequeteStatut.audienceProgrammee;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 160,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration:
                    const BoxDecoration(gradient: AppColors.headerGradient),
                padding:
                    const EdgeInsets.fromLTRB(20, 80, 20, 16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StatusBadge(statut: requete.statut),
                    const SizedBox(height: 6),
                    Text(
                      requete.titre,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Avocat
                  _SectionCard(
                    title: 'Avocat conseil',
                    icon: Icons.gavel,
                    children: [
                      _Row('Nom', 'Me ${requete.avocatNom}'),
                      _Row('Matricule', requete.avocatMatricule),
                      _Row('Email', requete.avocatEmail),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Référence et dates
                  _SectionCard(
                    title: 'Informations de la requête',
                    icon: Icons.info_outline,
                    children: [
                      _Row('Référence', requete.numeroReference,
                          valueColor: AppColors.primary),
                      _Row('Déposée le', fmt.format(requete.dateDepot)),
                      _Row('Ordre', requete.ordre.label),
                      _Row('Degré', requete.degree.label),
                      _Row('Procédure', requete.procedureApplicable),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Compétences
                  _SectionCard(
                    title: 'Compétences invoquées',
                    icon: Icons.rule,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: requete.competences
                            .map((c) => _CompChip(competence: c))
                            .toList(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Description
                  _SectionCard(
                    title: 'Exposé des faits',
                    icon: Icons.article_outlined,
                    children: [
                      Text(
                        requete.description,
                        style: const TextStyle(
                          height: 1.6,
                          color: AppColors.textPrimary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Document
                  if (requete.documentUrl != null ||
                      requete.documentPath != null) ...[
                    _SectionCard(
                      title: 'Document joint',
                      icon: Icons.attach_file,
                      children: [
                        GestureDetector(
                          onTap: requete.documentUrl != null
                              ? () => DocumentViewerService.ouvrirDocument(
                                    context,
                                    url: requete.documentUrl!,
                                    nom: requete.documentNom,
                                  )
                              : null,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: requete.documentUrl != null
                                  ? AppColors.primary.withOpacity(0.06)
                                  : AppColors.textLight.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: requete.documentUrl != null
                                    ? AppColors.primary.withOpacity(0.2)
                                    : AppColors.textLight.withOpacity(0.3),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  _documentIcon(requete.documentNom),
                                  color: requete.documentUrl != null
                                      ? AppColors.primary
                                      : AppColors.textLight,
                                  size: 28,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        requete.documentNom ??
                                            'Document officiel',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13,
                                        ),
                                      ),
                                      Text(
                                        requete.documentUrl != null
                                            ? 'Appuyer pour visualiser'
                                            : 'Document en cours d\'upload',
                                        style: TextStyle(
                                          color: requete.documentUrl != null
                                              ? AppColors.primary
                                              : AppColors.textSecondary,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  requete.documentUrl != null
                                      ? Icons.open_in_new
                                      : Icons.hourglass_empty,
                                  color: requete.documentUrl != null
                                      ? AppColors.primary
                                      : AppColors.textLight,
                                  size: 18,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Audience programmée
                  if (requete.dateAudience != null) ...[
                    _SectionCard(
                      title: 'Audience programmée',
                      icon: Icons.event,
                      children: [
                        _Row('Date',
                            DateFormat('dd/MM/yyyy', 'fr_FR')
                                .format(requete.dateAudience!),
                            valueColor: AppColors.statusAudience),
                        if (requete.salleAudience != null)
                          _Row('Salle', requete.salleAudience!),
                        if (requete.observations != null &&
                            requete.observations!.isNotEmpty)
                          _Row('Notes', requete.observations!),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],

                  const SizedBox(height: 8),

                  // Actions
                  if (canMettreEnCours) ...[
                    AppButton(
                      label: 'Marquer en cours de traitement',
                      onPressed: () async {
                        final ok = await context
                            .read<RequeteProvider>()
                            .mettreEnCours(requete.id);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(ok
                                  ? 'Requête marquée en cours'
                                  : 'Erreur'),
                              backgroundColor: ok
                                  ? AppColors.statusEnCours
                                  : AppColors.secondary,
                            ),
                          );
                          if (ok) Navigator.pop(context);
                        }
                      },
                      outlined: true,
                      color: AppColors.statusEnCours,
                      icon: const Icon(Icons.pending_outlined, size: 18),
                    ),
                    const SizedBox(height: 10),
                  ],

                  if (canValidate) ...[
                    AppButton(
                      label: 'Valider la requête',
                      onPressed: () => _valider(context),
                      icon: const Icon(Icons.check, size: 18),
                      color: AppColors.statusApprouvee,
                    ),
                    const SizedBox(height: 10),
                    AppButton(
                      label: 'Rejeter la requête',
                      onPressed: () => _rejeter(context),
                      outlined: true,
                      color: AppColors.secondary,
                    ),
                  ],

                  if (canProgrammer)
                    AppButton(
                      label: 'Programmer une audience',
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ProgrammationAudienceScreen(
                              requete: requete,
                            ),
                          ),
                        );
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.calendar_month, size: 18),
                      color: AppColors.statusAudience,
                    ),

                  if (canCloturer) ...[
                    AppButton(
                      label: 'Clôturer le dossier',
                      onPressed: () async {
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: const Text('Clôturer le dossier'),
                            content: const Text(
                              'Confirmez-vous la clôture de ce dossier après l\'audience ?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () =>
                                    Navigator.pop(context, false),
                                child: const Text('Annuler'),
                              ),
                              ElevatedButton(
                                onPressed: () =>
                                    Navigator.pop(context, true),
                                child: const Text('Clôturer'),
                              ),
                            ],
                          ),
                        );
                        if (confirmed != true || !context.mounted) return;
                        final ok = await context
                            .read<RequeteProvider>()
                            .cloturerRequete(requete.id);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(ok
                                  ? 'Dossier clôturé avec succès'
                                  : 'Erreur lors de la clôture'),
                              backgroundColor: ok
                                  ? AppColors.primary
                                  : AppColors.secondary,
                            ),
                          );
                          if (ok) Navigator.pop(context);
                        }
                      },
                      icon: const Icon(Icons.archive_outlined, size: 18),
                      color: AppColors.textSecondary,
                    ),
                  ],

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

IconData _documentIcon(String? nom) {
  final ext = nom?.split('.').last.toLowerCase() ?? '';
  if (['jpg', 'jpeg', 'png', 'gif'].contains(ext)) return Icons.image;
  if (ext == 'pdf') return Icons.picture_as_pdf;
  return Icons.attach_file;
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _SectionCard(
      {required this.title,
      required this.icon,
      required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Row(
              children: [
                Icon(icon, size: 16, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _Row(this.label, this.value, {this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              '$label :',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: valueColor ?? AppColors.textPrimary,
                fontSize: 13,
                fontWeight: valueColor != null
                    ? FontWeight.bold
                    : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CompChip extends StatelessWidget {
  final CompetenceType competence;
  const _CompChip({required this.competence});

  String get label {
    switch (competence) {
      case CompetenceType.territoriale:
        return 'Territoriale';
      case CompetenceType.materielle:
        return 'Matérielle';
      case CompetenceType.temporelle:
        return 'Temporelle';
      case CompetenceType.personnelle:
        return 'Personnelle';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
