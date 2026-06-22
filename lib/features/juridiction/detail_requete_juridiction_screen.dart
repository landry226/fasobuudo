import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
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
            expandedHeight: MediaQuery.of(context).size.height * 0.20,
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

                  // Suivi du dossier
                  _SuiviDossier(requete: requete),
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

                  // Documents joints
                  if (requete.documentsUrls.isNotEmpty ||
                      requete.documentsPaths.isNotEmpty) ...[
                    _SectionCard(
                      title: requete.documentsUrls.length > 1
                          ? 'Documents joints (${requete.documentsUrls.length})'
                          : 'Document joint',
                      icon: Icons.attach_file,
                      children: [
                        for (int i = 0; i < (requete.documentsUrls.isNotEmpty
                            ? requete.documentsUrls.length
                            : requete.documentsPaths.length); i++) ...[
                          _DocumentCard(
                            nom: i < requete.documentsNoms.length
                                ? requete.documentsNoms[i]
                                : 'Document ${i + 1}',
                            hasUrl: i < requete.documentsUrls.length,
                            onView: i < requete.documentsUrls.length
                                ? () => DocumentViewerService.ouvrirDocument(
                                      context,
                                      url: requete.documentsUrls[i],
                                      nom: i < requete.documentsNoms.length
                                          ? requete.documentsNoms[i]
                                          : null,
                                    )
                                : null,
                            onDownload: i < requete.documentsUrls.length
                                ? () async {
                                    final messenger =
                                        ScaffoldMessenger.of(context);
                                    final uri = Uri.parse(
                                        requete.documentsUrls[i]);
                                    if (await canLaunchUrl(uri)) {
                                      await launchUrl(uri,
                                          mode: LaunchMode
                                              .externalApplication);
                                    } else {
                                      messenger.showSnackBar(const SnackBar(
                                        content: Text(
                                            'Impossible de télécharger ce document'),
                                        backgroundColor: AppColors.secondary,
                                      ));
                                    }
                                  }
                                : null,
                          ),
                          if (i < (requete.documentsUrls.isNotEmpty
                                  ? requete.documentsUrls.length
                                  : requete.documentsPaths.length) - 1)
                            const SizedBox(height: 8),
                        ],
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

class _DocumentCard extends StatelessWidget {
  final String nom;
  final bool hasUrl;
  final VoidCallback? onView;
  final VoidCallback? onDownload;

  const _DocumentCard({
    required this.nom,
    required this.hasUrl,
    this.onView,
    this.onDownload,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: hasUrl
            ? AppColors.primary.withOpacity(0.06)
            : AppColors.textLight.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: hasUrl
              ? AppColors.primary.withOpacity(0.2)
              : AppColors.textLight.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            _documentIcon(nom),
            color: hasUrl ? AppColors.primary : AppColors.textLight,
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nom,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  hasUrl ? 'Disponible' : 'En cours d\'upload...',
                  style: TextStyle(
                    color: hasUrl
                        ? AppColors.statusApprouvee
                        : AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          if (hasUrl) ...[
            // Bouton Visualiser
            Tooltip(
              message: 'Visualiser',
              child: InkWell(
                onTap: onView,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.visibility_outlined,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Bouton Télécharger
            Tooltip(
              message: 'Télécharger',
              child: InkWell(
                onTap: onDownload,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.statusApprouvee.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.download_rounded,
                    color: AppColors.statusApprouvee,
                    size: 20,
                  ),
                ),
              ),
            ),
          ] else
            const Icon(Icons.hourglass_empty,
                color: AppColors.textLight, size: 20),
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

// ─── Stepper de suivi (côté greffier) ────────────────────────────────────────

enum _EtatJ { fait, actionRequise, enCours, attente, erreur }

class _EtapeJ {
  final String titre;
  final String detail;
  final String? actionLabel;
  final IconData icone;
  final _EtatJ etat;
  const _EtapeJ({
    required this.titre,
    required this.detail,
    this.actionLabel,
    required this.icone,
    required this.etat,
  });
}

class _SuiviDossier extends StatelessWidget {
  final RequeteModel requete;
  const _SuiviDossier({required this.requete});

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('dd/MM/yyyy à HH:mm', 'fr_FR');
    final fmtDate = DateFormat('dd MMM yyyy', 'fr_FR');
    final bool rejete = requete.statut == RequeteStatut.rejetee;

    // ── Calcul de l'état de chaque étape ──────────────────────────────────

    _EtatJ etatPrise;
    String detailPrise;
    String? actionPrise;
    switch (requete.statut) {
      case RequeteStatut.enAttente:
        etatPrise = _EtatJ.actionRequise;
        detailPrise = 'Dossier en attente d\'examen';
        actionPrise = 'Marquer en cours de traitement';
        break;
      case RequeteStatut.enCours:
        etatPrise = _EtatJ.enCours;
        detailPrise = 'Dossier en cours d\'examen';
        break;
      default:
        etatPrise = _EtatJ.fait;
        detailPrise = 'Dossier pris en charge';
        break;
    }

    _EtatJ etatDecision;
    String detailDecision;
    String? actionDecision;
    switch (requete.statut) {
      case RequeteStatut.enAttente:
        etatDecision = _EtatJ.attente;
        detailDecision = 'Décision non encore rendue';
        break;
      case RequeteStatut.enCours:
        etatDecision = _EtatJ.actionRequise;
        detailDecision = 'En attente de votre décision';
        actionDecision = 'Valider ou rejeter le dossier';
        break;
      case RequeteStatut.rejetee:
        etatDecision = _EtatJ.erreur;
        detailDecision = requete.motifRejet?.isNotEmpty == true
            ? requete.motifRejet!
            : 'Dossier rejeté';
        break;
      default:
        etatDecision = _EtatJ.fait;
        detailDecision = requete.observations?.isNotEmpty == true
            ? requete.observations!
            : 'Dossier approuvé';
        break;
    }

    _EtatJ etatAudience = _EtatJ.attente;
    String detailAudience = 'En attente de programmation';
    String? actionAudience;
    if (!rejete) {
      switch (requete.statut) {
        case RequeteStatut.approuvee:
          etatAudience = _EtatJ.actionRequise;
          detailAudience = 'Audience non encore programmée';
          actionAudience = 'Programmer une audience';
          break;
        case RequeteStatut.audienceProgrammee:
          etatAudience = _EtatJ.enCours;
          detailAudience = requete.dateAudience != null
              ? '${fmtDate.format(requete.dateAudience!)}${requete.salleAudience != null ? '\n${requete.salleAudience}' : ''}'
              : 'Audience programmée';
          actionAudience = 'Clôturer après l\'audience';
          break;
        case RequeteStatut.cloturee:
          etatAudience = _EtatJ.fait;
          detailAudience = requete.dateAudience != null
              ? fmtDate.format(requete.dateAudience!)
              : 'Audience tenue';
          break;
        default:
          etatAudience = _EtatJ.attente;
          detailAudience = 'En attente de programmation';
          break;
      }
    }

    final _EtatJ etatCloture = requete.statut == RequeteStatut.cloturee
        ? _EtatJ.fait
        : requete.statut == RequeteStatut.audienceProgrammee
            ? _EtatJ.actionRequise
            : _EtatJ.attente;

    // ── Construction des étapes ───────────────────────────────────────────

    final etapes = <_EtapeJ>[
      _EtapeJ(
        titre: 'Requête reçue',
        detail: '${fmt.format(requete.dateDepot)}\nMe ${requete.avocatNom}',
        icone: Icons.inbox,
        etat: _EtatJ.fait,
      ),
      _EtapeJ(
        titre: 'Prise en charge',
        detail: detailPrise,
        actionLabel: actionPrise,
        icone: Icons.manage_search,
        etat: etatPrise,
      ),
      _EtapeJ(
        titre: rejete ? 'Requête rejetée' : 'Décision rendue',
        detail: detailDecision,
        actionLabel: actionDecision,
        icone: rejete ? Icons.cancel_outlined : Icons.gavel,
        etat: etatDecision,
      ),
      if (!rejete) ...[
        _EtapeJ(
          titre: 'Audience',
          detail: detailAudience,
          actionLabel: actionAudience,
          icone: Icons.event,
          etat: etatAudience,
        ),
        _EtapeJ(
          titre: 'Dossier clôturé',
          detail: requete.statut == RequeteStatut.cloturee
              ? 'Procédure terminée'
              : requete.statut == RequeteStatut.audienceProgrammee
                  ? 'En attente de clôture après audience'
                  : 'En attente',
          actionLabel: requete.statut == RequeteStatut.audienceProgrammee
              ? 'Clôturer le dossier'
              : null,
          icone: Icons.lock_outline,
          etat: etatCloture,
        ),
      ],
    ];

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
                const Icon(Icons.timeline, size: 16, color: AppColors.primary),
                const SizedBox(width: 8),
                const Text(
                  'Suivi du dossier',
                  style: TextStyle(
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
              children: [
                for (int i = 0; i < etapes.length; i++)
                  _EtapeItemJ(
                    data: etapes[i],
                    isLast: i == etapes.length - 1,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EtapeItemJ extends StatelessWidget {
  final _EtapeJ data;
  final bool isLast;
  const _EtapeItemJ({required this.data, required this.isLast});

  Color get _couleur {
    switch (data.etat) {
      case _EtatJ.fait:
        return AppColors.statusApprouvee;
      case _EtatJ.actionRequise:
        return AppColors.statusEnAttente;
      case _EtatJ.enCours:
        return AppColors.statusEnCours;
      case _EtatJ.erreur:
        return AppColors.statusRejetee;
      case _EtatJ.attente:
        return AppColors.textLight;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _couleur;
    final isPending = data.etat == _EtatJ.attente;
    final isDone = data.etat == _EtatJ.fait;
    final isError = data.etat == _EtatJ.erreur;
    final isAction = data.etat == _EtatJ.actionRequise;
    final isCurrent = data.etat == _EtatJ.enCours;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Colonne gauche : cercle + ligne
          SizedBox(
            width: 40,
            child: Column(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isPending ? Colors.transparent : color.withOpacity(0.12),
                    border: Border.all(
                      color: isPending
                          ? AppColors.textLight.withOpacity(0.35)
                          : color,
                      width: (isAction || isCurrent) ? 2.5 : 1.5,
                    ),
                  ),
                  child: Icon(
                    isDone
                        ? Icons.check
                        : isError
                            ? Icons.close
                            : isAction
                                ? Icons.priority_high
                                : data.icone,
                    color: isPending
                        ? AppColors.textLight.withOpacity(0.45)
                        : color,
                    size: 16,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 3),
                      decoration: BoxDecoration(
                        color: isDone
                            ? color.withOpacity(0.25)
                            : AppColors.textLight.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          // Colonne droite : titre + détail + badge action
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 20, top: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.titre,
                    style: TextStyle(
                      fontWeight: (isDone || isAction || isCurrent || isError)
                          ? FontWeight.w700
                          : FontWeight.w500,
                      fontSize: 13.5,
                      color: isPending
                          ? AppColors.textLight
                          : isError
                              ? AppColors.statusRejetee
                              : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    data.detail,
                    style: TextStyle(
                      fontSize: 12,
                      color: isPending
                          ? AppColors.textLight.withOpacity(0.7)
                          : isError
                              ? AppColors.statusRejetee.withOpacity(0.75)
                              : AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                  if (data.actionLabel != null) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                            color: color.withOpacity(0.35)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.arrow_forward,
                              size: 11, color: color),
                          const SizedBox(width: 4),
                          Text(
                            data.actionLabel!,
                            style: TextStyle(
                              color: color,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
