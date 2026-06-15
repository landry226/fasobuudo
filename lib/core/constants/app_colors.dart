import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Couleurs nationales du Burkina Faso
  static const Color primary = Color(0xFF006837); // Vert national
  static const Color secondary = Color(0xFFEF1923); // Rouge national
  static const Color accent = Color(0xFFD4AF37); // Or (balance de la justice)

  // Surfaces
  static const Color background = Color(0xFFF5F7FA);
  static const Color surface = Colors.white;
  static const Color surfaceVariant = Color(0xFFEEF2F7);

  // Textes
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6C757D);
  static const Color textLight = Color(0xFFADB5BD);

  // Statuts des requêtes
  static const Color statusEnAttente = Color(0xFFFF9800);
  static const Color statusEnCours = Color(0xFF2196F3);
  static const Color statusApprouvee = Color(0xFF4CAF50);
  static const Color statusRejetee = Color(0xFFF44336);
  static const Color statusAudience = Color(0xFF9C27B0);

  // Ordres juridictionnels
  static const Color civil = Color(0xFF1565C0);
  static const Color administratif = Color(0xFF2E7D32);
  static const Color commercial = Color(0xFFE65100);
  static const Color penal = Color(0xFFC62828);
  static const Color constitutionnel = Color(0xFF4A148C);

  // Dégradés
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF006837), Color(0xFF00A550)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient headerGradient = LinearGradient(
    colors: [Color(0xFF1A3C5E), Color(0xFF006837)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
