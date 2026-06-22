import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/constants/app_colors.dart';
import '../core/models/requete_model.dart';
import '../core/models/juridiction_model.dart';
import 'status_badge.dart';

class RequeteCard extends StatelessWidget {
  final RequeteModel requete;
  final VoidCallback? onTap;
  final bool showAvocat;

  const RequeteCard({
    super.key,
    required this.requete,
    this.onTap,
    this.showAvocat = false,
  });

  Color get _ordreColor {
    switch (requete.ordre) {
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

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('dd/MM/yyyy', 'fr_FR');

    final screenW = MediaQuery.of(context).size.width;
    final cardPad = screenW > 400 ? 16.0 : 12.0;
    final cardMarginH = screenW > 400 ? 16.0 : 10.0;

    return Card(
      margin: EdgeInsets.symmetric(horizontal: cardMarginH, vertical: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: EdgeInsets.all(cardPad),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // En-tête
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _ordreColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      requete.ordre.shortLabel,
                      style: TextStyle(
                        color: _ordreColor,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      requete.degree.label,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  const Spacer(),
                  StatusBadge(statut: requete.statut, small: true),
                ],
              ),
              const SizedBox(height: 10),

              // Titre
              Text(
                requete.titre,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: AppColors.textPrimary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),

              // Référence et juridiction
              Text(
                requete.numeroReference,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.business, size: 14,
                      color: AppColors.textSecondary),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      requete.juridictionNom,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),

              // Avocat (si visible)
              if (showAvocat) ...[
                Row(
                  children: [
                    const Icon(Icons.person, size: 14,
                        color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      'Me ${requete.avocatNom}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
              ],

              // Bas de carte
              Row(
                children: [
                  const Icon(Icons.calendar_today,
                      size: 13, color: AppColors.textLight),
                  const SizedBox(width: 4),
                  Text(
                    'Déposée le ${fmt.format(requete.dateDepot)}',
                    style: const TextStyle(
                        color: AppColors.textLight, fontSize: 11),
                  ),
                  const Spacer(),
                  if (requete.dateAudience != null) ...[
                    const Icon(Icons.event, size: 13,
                        color: AppColors.statusAudience),
                    const SizedBox(width: 4),
                    Text(
                      'Audience: ${fmt.format(requete.dateAudience!)}',
                      style: const TextStyle(
                        color: AppColors.statusAudience,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  if (requete.documentsPaths.isNotEmpty) ...[
                    const Icon(Icons.attach_file,
                        size: 14, color: AppColors.textLight),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
