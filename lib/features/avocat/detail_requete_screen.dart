import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/models/requete_model.dart';
import '../../core/models/juridiction_model.dart';
import '../../core/providers/requete_provider.dart';
import '../../core/services/document_viewer_service.dart';
import '../../core/services/pdf_service.dart';
import '../../widgets/status_badge.dart';

class DetailRequeteScreen extends StatelessWidget {
  final RequeteModel requete;
  const DetailRequeteScreen({super.key, required this.requete});

  Future<void> _annuler(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Annuler la requête'),
        content: const Text(
          'Voulez-vous retirer cette requête ? Cette action est irréversible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Non, conserver'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
                foregroundColor: AppColors.secondary),
            child: const Text('Oui, annuler'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final ok =
        await context.read<RequeteProvider>().annulerRequete(requete.id);
    if (context.mounted) {
      if (ok) {
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erreur lors de l\'annulation'),
            backgroundColor: AppColors.secondary,
          ),
        );
      }
    }
  }

  Future<void> _telechargerPdf(BuildContext context) async {
    try {
      await PdfService.genererRecuRequete(requete);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur génération PDF : $e'),
            backgroundColor: AppColors.secondary,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('dd/MM/yyyy à HH:mm', 'fr_FR');
    final fmtDate = DateFormat('dd MMMM yyyy', 'fr_FR');

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _telechargerPdf(context),
        icon: const Icon(Icons.picture_as_pdf),
        label: const Text('Télécharger PDF'),
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 160,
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
                  // Référence
                  _InfoCard(
                    children: [
                      _InfoRow(
                          icon: Icons.tag,
                          label: 'Référence',
                          value: requete.numeroReference,
                          valueColor: AppColors.primary),
                      _InfoRow(
                          icon: Icons.calendar_today,
                          label: 'Déposée le',
                          value: fmt.format(requete.dateDepot)),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Juridiction
                  _SectionTitle(title: 'Juridiction'),
                  _InfoCard(
                    children: [
                      _InfoRow(
                          icon: Icons.account_balance,
                          label: 'Juridiction',
                          value: requete.juridictionNom),
                      _InfoRow(
                          icon: Icons.category,
                          label: 'Ordre',
                          value: requete.ordre.label),
                      _InfoRow(
                          icon: Icons.layers,
                          label: 'Degré',
                          value: requete.degree.label),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Compétences
                  _SectionTitle(title: 'Compétences'),
                  _InfoCard(
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: requete.competences.map((c) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color:
                                  AppColors.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _competenceLabel(c),
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 8),
                      _InfoRow(
                          icon: Icons.description,
                          label: 'Procédure',
                          value: requete.procedureApplicable),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Description
                  _SectionTitle(title: 'Exposé des faits'),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 6)
                      ],
                    ),
                    child: Text(
                      requete.description,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        height: 1.6,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Document
                  if (requete.documentUrl != null ||
                      requete.documentPath != null) ...[
                    _SectionTitle(title: 'Document joint'),
                    GestureDetector(
                      onTap: requete.documentUrl != null
                          ? () => DocumentViewerService.ouvrirDocument(
                                context,
                                url: requete.documentUrl!,
                                nom: requete.documentNom,
                              )
                          : null,
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: AppColors.primary.withOpacity(0.2)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                _documentIcon(requete.documentNom),
                                color: AppColors.primary,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    requete.documentNom ?? 'Document joint',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    requete.documentUrl != null
                                        ? 'Appuyer pour visualiser'
                                        : 'Document en attente d\'upload',
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              requete.documentUrl != null
                                  ? Icons.open_in_new
                                  : Icons.cloud_upload_outlined,
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Audience
                  if (requete.dateAudience != null) ...[
                    _SectionTitle(title: 'Audience programmée'),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.statusAudience.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: AppColors.statusAudience.withOpacity(0.4)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.event,
                              color: AppColors.statusAudience, size: 32),
                          const SizedBox(width: 14),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                fmtDate.format(requete.dateAudience!),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: AppColors.statusAudience,
                                ),
                              ),
                              if (requete.salleAudience != null)
                                Text(
                                  requete.salleAudience!,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 13,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Observations du greffier
                  if (requete.observations != null &&
                      requete.observations!.isNotEmpty) ...[
                    _SectionTitle(title: 'Observations du greffier'),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: AppColors.primary.withOpacity(0.2)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.comment_outlined,
                              color: AppColors.primary, size: 18),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              requete.observations!,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 13,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Motif de rejet
                  if (requete.statut == RequeteStatut.rejetee &&
                      requete.motifRejet != null) ...[
                    _SectionTitle(title: 'Motif de rejet'),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.secondary.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: AppColors.secondary.withOpacity(0.3)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.error_outline,
                              color: AppColors.secondary, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              requete.motifRejet!,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Bouton annulation (seulement si en attente)
                  if (requete.statut == RequeteStatut.enAttente) ...[
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => _annuler(context),
                      icon: const Icon(Icons.cancel_outlined, size: 18),
                      label: const Text('Annuler cette requête'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.secondary,
                        side:
                            const BorderSide(color: AppColors.secondary),
                        minimumSize: const Size(double.infinity, 48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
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

  IconData _documentIcon(String? nom) {
    final ext = nom?.split('.').last.toLowerCase() ?? '';
    if (['jpg', 'jpeg', 'png', 'gif'].contains(ext)) return Icons.image;
    if (ext == 'pdf') return Icons.picture_as_pdf;
    return Icons.attach_file;
  }

  String _competenceLabel(CompetenceType c) {
    switch (c) {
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
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 15,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final List<Widget> children;
  const _InfoCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6)
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppColors.textSecondary),
          const SizedBox(width: 8),
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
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
