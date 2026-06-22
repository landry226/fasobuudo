import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/models/user_model.dart';
import 'login_screen.dart';

class ProfileSelectionScreen extends StatelessWidget {
  const ProfileSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;
    final emojiSize = (screenH * 0.07).clamp(40.0, 70.0);
    final titleSize = (screenW * 0.07).clamp(20.0, 30.0);
    final sectionSize = (screenW * 0.045).clamp(14.0, 20.0);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.headerGradient),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: screenW > 600 ? 80 : 24,
              vertical: 16,
            ),
            child: Column(
              children: [
                const Spacer(),

                // Header
                Text(
                  '⚖',
                  style: TextStyle(fontSize: emojiSize),
                ),
                const SizedBox(height: 12),
                Text(
                  'FASO BÛÛDO',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: titleSize,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'La justice plus proche de vous',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontStyle: FontStyle.italic,
                  ),
                  textAlign: TextAlign.center,
                ),
                const Spacer(),

                // Choix du profil
                Text(
                  'Choisissez votre profil',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: sectionSize,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 24),

                _ProfileCard(
                  icon: Icons.gavel,
                  title: 'Avocat',
                  subtitle: 'Déposez et suivez vos requêtes judiciaires',
                  role: UserRole.avocat,
                  color: const Color(0xFF1565C0),
                ),
                const SizedBox(height: 14),
                _ProfileCard(
                  icon: Icons.account_balance,
                  title: 'Greffier / Juridiction',
                  subtitle: 'Gérez les requêtes et programmez les audiences',
                  role: UserRole.greffier,
                  color: const Color(0xFF2E7D32),
                ),
                const SizedBox(height: 14),
                _ProfileCard(
                  icon: Icons.admin_panel_settings,
                  title: 'Administrateur',
                  subtitle: 'Supervision nationale et gestion du système',
                  role: UserRole.admin,
                  color: const Color(0xFF6A1B9A),
                ),
                const Spacer(),

                // Version
                const Text(
                  'v1.0.0 — Burkina Faso',
                  style: TextStyle(color: Colors.white38, fontSize: 12),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final UserRole role;
  final Color color;

  const _ProfileCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.role,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => LoginScreen(role: role),
          ),
        ),
        borderRadius: BorderRadius.circular(16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final iconBox = w > 320 ? 52.0 : 42.0;
            final iconSz = w > 320 ? 26.0 : 20.0;
            final titleSz = w > 320 ? 16.0 : 13.0;
            final subSz = w > 320 ? 12.0 : 10.5;
            return Container(
              padding: EdgeInsets.symmetric(
                  horizontal: w > 320 ? 20 : 12, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Container(
                    width: iconBox,
                    height: iconBox,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: Colors.white, size: iconSz),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: titleSz,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: subSz,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios,
                      color: Colors.white54, size: 16),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
