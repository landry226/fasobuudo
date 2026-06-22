import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/models/requete_model.dart';
import '../../core/models/juridiction_model.dart';
import '../../core/services/document_viewer_service.dart';
import '../../widgets/status_badge.dart';

class AdminDetailRequeteScreen extends StatelessWidget {
  final RequeteModel requete;
  const AdminDetailRequeteScreen({super.key, required this.requete});


  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('dd/MM/yyyy à HH:mm', 'fr_FR');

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
                padding: const EdgeInsets.fromLTRB(20, 80, 20, 16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        StatusBadge(statut: requete.statut),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white24,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.visibility,
                                  color: Colors.white, size: 11),
                              SizedBox(width: 4),
                              Text(
                                'Supervision',
                                style: TextStyle(
                                    color: Colors.white, fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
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
                  // Référence
                  _SectionCard(
                    title: 'Référence',
                    icon: Icons.tag,
                    children: [
                      _Row('Référence', requete.numeroReference,
                          valueColor: AppColors.primary),
                      _Row('Déposée le', fmt.format(requete.dateDepot)),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Stepper supervision
                  _SupervisionStepper(requete: requete),
                  const SizedBox(height: 12),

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

                  // Juridiction
                  _SectionCard(
                    title: 'Juridiction',
                    icon: Icons.account_balance,
                    children: [
                      _Row('Juridiction', requete.juridictionNom),
                      _Row('Ordre', requete.ordre.label),
                      _Row('Degré', requete.degree.label),
                      _Row('Procédu'
                          're', requete.procedureApplicable),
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
                          GestureDetector(
                            onTap: i < requete.documentsUrls.length
                                ? () => DocumentViewerService.ouvrirDocument(
                                      context,
                                      url: requete.documentsUrls[i],
                                      nom: i < requete.documentsNoms.length
                                          ? requete.documentsNoms[i]
                                          : null,
                                    )
                                : null,
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: i < requete.documentsUrls.length
                                    ? AppColors.primary.withOpacity(0.06)
                                    : AppColors.textLight.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: i < requete.documentsUrls.length
                                      ? AppColors.primary.withOpacity(0.2)
                                      : AppColors.textLight.withOpacity(0.3),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    _documentIcon(i < requete.documentsNoms.length
                                        ? requete.documentsNoms[i]
                                        : null),
                                    color: i < requete.documentsUrls.length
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
                                          i < requete.documentsNoms.length
                                              ? requete.documentsNoms[i]
                                              : 'Document ${i + 1}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13,
                                          ),
                                        ),
                                        Text(
                                          i < requete.documentsUrls.length
                                              ? 'Appuyer pour visualiser'
                                              : 'Document en cours d\'upload',
                                          style: TextStyle(
                                            color: i < requete.documentsUrls.length
                                                ? AppColors.primary
                                                : AppColors.textSecondary,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    i < requete.documentsUrls.length
                                        ? Icons.open_in_new
                                        : Icons.hourglass_empty,
                                    color: i < requete.documentsUrls.length
                                        ? AppColors.primary
                                        : AppColors.textLight,
                                    size: 18,
                                  ),
                                ],
                              ),
                            ),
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

                  const SizedBox(height: 20),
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

// ─── Stepper supervision (lecture seule) ─────────────────────────────────────

enum _EtatA { fait, enCours, attente, erreur }

class _EtapeA {
  final String titre;
  final String detail;
  final IconData icone;
  final _EtatA etat;
  const _EtapeA({
    required this.titre,
    required this.detail,
    required this.icone,
    required this.etat,
  });
}

class _SupervisionStepper extends StatelessWidget {
  final RequeteModel requete;
  const _SupervisionStepper({required this.requete});

  _EtatA _etat(List<RequeteStatut> faits, List<RequeteStatut> enCours) {
    if (enCours.contains(requete.statut)) return _EtatA.enCours;
    if (faits.contains(requete.statut)) return _EtatA.fait;
    return _EtatA.attente;
  }

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('dd/MM/yyyy à HH:mm', 'fr_FR');
    final fmtDate = DateFormat('dd MMM yyyy', 'fr_FR');
    final bool rejete = requete.statut == RequeteStatut.rejetee;

    final etatPrise = _etat(
      [
        RequeteStatut.approuvee,
        RequeteStatut.rejetee,
        RequeteStatut.audienceProgrammee,
        RequeteStatut.cloturee,
      ],
      [RequeteStatut.enCours],
    );

    final etatDecision = rejete
        ? _EtatA.erreur
        : _etat(
            [
              RequeteStatut.approuvee,
              RequeteStatut.audienceProgrammee,
              RequeteStatut.cloturee,
            ],
            [],
          );

    _EtatA etatAudience = _EtatA.attente;
    String detailAudience = 'En attente de programmation';
    if (!rejete) {
      switch (requete.statut) {
        case RequeteStatut.audienceProgrammee:
          etatAudience = _EtatA.enCours;
          detailAudience = requete.dateAudience != null
              ? '${fmtDate.format(requete.dateAudience!)}${requete.salleAudience != null ? '\n${requete.salleAudience}' : ''}'
              : 'Audience programmée';
          break;
        case RequeteStatut.cloturee:
          etatAudience = _EtatA.fait;
          detailAudience = requete.dateAudience != null
              ? fmtDate.format(requete.dateAudience!)
              : 'Audience tenue';
          break;
        default:
          etatAudience = _EtatA.attente;
          break;
      }
    }

    final etapes = <_EtapeA>[
      _EtapeA(
        titre: 'Requête déposée',
        detail:
            '${fmt.format(requete.dateDepot)}\nMe ${requete.avocatNom} — ${requete.juridictionNom}',
        icone: Icons.send,
        etat: _EtatA.fait,
      ),
      _EtapeA(
        titre: 'Prise en charge',
        detail: etatPrise == _EtatA.attente
            ? 'En attente de prise en charge'
            : etatPrise == _EtatA.enCours
                ? 'En cours d\'examen par le greffier'
                : 'Dossier examiné',
        icone: Icons.manage_search,
        etat: etatPrise,
      ),
      _EtapeA(
        titre: rejete ? 'Requête rejetée' : 'Décision du greffier',
        detail: rejete
            ? (requete.motifRejet?.isNotEmpty == true
                ? requete.motifRejet!
                : 'Dossier non recevable')
            : etatDecision == _EtatA.fait
                ? (requete.observations?.isNotEmpty == true
                    ? requete.observations!
                    : 'Dossier approuvé')
                : 'Décision non encore rendue',
        icone: rejete ? Icons.cancel_outlined : Icons.gavel,
        etat: etatDecision,
      ),
      if (!rejete) ...[
        _EtapeA(
          titre: 'Audience',
          detail: detailAudience,
          icone: Icons.event,
          etat: etatAudience,
        ),
        _EtapeA(
          titre: 'Dossier clôturé',
          detail: requete.statut == RequeteStatut.cloturee
              ? 'Procédure terminée'
              : 'En attente de clôture',
          icone: Icons.lock_outline,
          etat: requete.statut == RequeteStatut.cloturee
              ? _EtatA.fait
              : _EtatA.attente,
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
                const Icon(Icons.timeline, size: 16, color: Color(0xFF4A148C)),
                const SizedBox(width: 8),
                const Text(
                  'Progression du dossier',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4A148C).withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Lecture seule',
                    style: TextStyle(
                      fontSize: 10,
                      color: Color(0xFF4A148C),
                      fontWeight: FontWeight.w600,
                    ),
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
                  _EtapeItemA(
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

class _EtapeItemA extends StatelessWidget {
  final _EtapeA data;
  final bool isLast;
  const _EtapeItemA({required this.data, required this.isLast});

  Color get _couleur {
    switch (data.etat) {
      case _EtatA.fait:
        return AppColors.statusApprouvee;
      case _EtatA.enCours:
        return AppColors.statusEnCours;
      case _EtatA.erreur:
        return AppColors.statusRejetee;
      case _EtatA.attente:
        return AppColors.textLight;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _couleur;
    final isPending = data.etat == _EtatA.attente;
    final isDone = data.etat == _EtatA.fait;
    final isError = data.etat == _EtatA.erreur;
    final isCurrent = data.etat == _EtatA.enCours;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 40,
            child: Column(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isPending
                        ? Colors.transparent
                        : color.withOpacity(0.1),
                    border: Border.all(
                      color: isPending
                          ? AppColors.textLight.withOpacity(0.35)
                          : color,
                      width: isCurrent ? 2.5 : 1.5,
                    ),
                  ),
                  child: Icon(
                    isDone
                        ? Icons.check
                        : isError
                            ? Icons.close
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
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 20, top: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.titre,
                    style: TextStyle(
                      fontWeight: (isDone || isCurrent || isError)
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
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Widgets utilitaires ─────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;
  const _SectionCard(
      {required this.title, required this.icon, required this.children});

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
                  color: AppColors.textSecondary, fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: valueColor ?? AppColors.textPrimary,
                fontSize: 13,
                fontWeight:
                    valueColor != null ? FontWeight.bold : FontWeight.w500,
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
