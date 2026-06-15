import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/models/requete_model.dart';

class StatusBadge extends StatelessWidget {
  final RequeteStatut statut;
  final bool small;

  const StatusBadge({super.key, required this.statut, this.small = false});

  Color get _color {
    switch (statut) {
      case RequeteStatut.enAttente:
        return AppColors.statusEnAttente;
      case RequeteStatut.enCours:
        return AppColors.statusEnCours;
      case RequeteStatut.approuvee:
        return AppColors.statusApprouvee;
      case RequeteStatut.rejetee:
        return AppColors.statusRejetee;
      case RequeteStatut.audienceProgrammee:
        return AppColors.statusAudience;
      case RequeteStatut.cloturee:
        return AppColors.textSecondary;
    }
  }

  IconData get _icon {
    switch (statut) {
      case RequeteStatut.enAttente:
        return Icons.hourglass_empty;
      case RequeteStatut.enCours:
        return Icons.sync;
      case RequeteStatut.approuvee:
        return Icons.check_circle;
      case RequeteStatut.rejetee:
        return Icons.cancel;
      case RequeteStatut.audienceProgrammee:
        return Icons.event;
      case RequeteStatut.cloturee:
        return Icons.lock;
    }
  }

  @override
  Widget build(BuildContext context) {
    final fontSize = small ? 11.0 : 12.0;
    final padding = small
        ? const EdgeInsets.symmetric(horizontal: 8, vertical: 3)
        : const EdgeInsets.symmetric(horizontal: 10, vertical: 5);

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: _color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _color.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icon, size: small ? 12 : 14, color: _color),
          const SizedBox(width: 4),
          Text(
            statut.label,
            style: TextStyle(
              color: _color,
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
