import 'dart:async';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/models/juridiction_model.dart';
import '../../core/models/user_model.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/models/requete_model.dart';
import '../../core/providers/requete_provider.dart';
import '../../core/providers/juridiction_provider.dart';
import '../../core/services/data_service.dart';
import '../../core/services/firestore_service.dart';
import '../../core/services/pdf_service.dart';
import '../../core/widgets/pdf_preview_page.dart';
import '../../widgets/app_button.dart';
import '../auth/profile_selection_screen.dart';
import '../profile/profile_screen.dart';
import 'admin_detail_requete_screen.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  // Utilisateurs
  final _firestoreService = FirestoreService();
  StreamSubscription<List<UserModel>>? _usersSub;
  List<UserModel> _users = [];
  bool _usersLoading = true;
  UserRole? _roleFilter;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 4, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
    _usersSub = _firestoreService.tousUtilisateursStream().listen((list) {
      if (mounted) setState(() { _users = list; _usersLoading = false; });
    });
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _usersSub?.cancel();
    super.dispose();
  }

  void _loadData() {
    context.read<RequeteProvider>().chargerToutesRequetes();
    context.read<JuridictionProvider>().charger();
  }

  Future<void> _genererRapport() async {
    final reqProvider = context.read<RequeteProvider>();
    if (reqProvider.requetes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Aucune donnée disponible pour le rapport')),
      );
      return;
    }

    String? periodeChoisie;
    await showModalBottomSheet(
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
                  borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 16),
            const Text('Générer un rapport',
                style:
                    TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            const Text('Sélectionnez la période du rapport',
                style: TextStyle(
                    color: AppColors.textSecondary, fontSize: 13)),
            const SizedBox(height: 20),
            ...[
              ('Cette semaine', 'week'),
              ('Ce mois', 'month'),
              ('Ce trimestre', 'quarter'),
              ('Cette année', 'year'),
              ('Toutes les données', 'all'),
            ].map((item) => ListTile(
                  leading: const Icon(Icons.calendar_today,
                      color: AppColors.primary, size: 20),
                  title: Text(item.$1,
                      style:
                          const TextStyle(fontWeight: FontWeight.w600)),
                  trailing:
                      const Icon(Icons.arrow_forward_ios, size: 14),
                  onTap: () {
                    periodeChoisie = item.$2;
                    Navigator.pop(_);
                  },
                )),
          ],
        ),
      ),
    );

    if (periodeChoisie == null || !mounted) return;

    final now = DateTime.now();
    DateTime dateDebut;
    String periodeLabel;

    switch (periodeChoisie) {
      case 'week':
        dateDebut = now.subtract(const Duration(days: 7));
        periodeLabel = 'Semaine courante';
      case 'month':
        dateDebut = DateTime(now.year, now.month, 1);
        periodeLabel = 'Mois de ${DateFormat('MMMM yyyy', 'fr_FR').format(now)}';
      case 'quarter':
        final q = ((now.month - 1) ~/ 3) * 3 + 1;
        dateDebut = DateTime(now.year, q, 1);
        periodeLabel = 'Trimestre ${(q / 3).ceil()} - ${now.year}';
      case 'year':
        dateDebut = DateTime(now.year, 1, 1);
        periodeLabel = 'Année ${now.year}';
      default:
        dateDebut = DateTime(2020);
        periodeLabel = 'Toutes les données';
    }

    if (!mounted) return;
    final fmt2 = DateFormat('yyyyMMdd', 'fr_FR');
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PdfPreviewPage(
          filename:
              'Rapport_FASOBUUDO_${periodeLabel.replaceAll(' ', '_')}_${fmt2.format(now)}.pdf',
          buildPdf: () => PdfService.genererRapport(
            requetes: reqProvider.requetes,
            periode: periodeLabel,
            dateDebut: dateDebut,
            dateFin: now,
          ),
        ),
      ),
    );
  }

  Future<void> _logout() async {
    await context.read<AuthProvider>().logout();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const ProfileSelectionScreen()),
        (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final reqProvider = context.watch<RequeteProvider>();
    final jurProvider = context.watch<JuridictionProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('FASO BÛÛDO — Admin'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadData,
          ),
          IconButton(
            tooltip: 'Générer un rapport PDF',
            icon: const Icon(Icons.assessment_outlined, color: Colors.white),
            onPressed: _genererRapport,
          ),
          IconButton(
            icon: const Icon(Icons.account_circle_outlined,
                color: Colors.white),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: _logout,
          ),
        ],
        bottom: TabBar(
          controller: _tabCtrl,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          indicatorColor: AppColors.accent,
          isScrollable: true,
          tabs: const [
            Tab(text: 'Tableau de bord'),
            Tab(text: 'Juridictions'),
            Tab(text: 'Requêtes'),
            Tab(text: 'Utilisateurs'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _buildDashboard(user, reqProvider.stats, jurProvider),
          _buildJuridictions(jurProvider),
          _buildRequetes(reqProvider),
          _buildUtilisateurs(),
        ],
      ),
    );
  }

  Widget _buildDashboard(
      user, Map<String, int> stats, JuridictionProvider jurProvider) {
    final reqProvider = context.watch<RequeteProvider>();
    return RefreshIndicator(
      onRefresh: () async => _loadData(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // En-tête admin
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF4A148C), Color(0xFF7B1FA2)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(
                    color: Colors.white24,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.admin_panel_settings,
                      color: Colors.white, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.fullName ?? 'Administrateur',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text(
                        'Supervision nationale',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Statistiques globales
          const Text(
            'Statistiques nationales',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final cols = w > 600 ? 4 : w > 380 ? 3 : 2;
              final ratio = w > 600 ? 1.8 : w > 380 ? 1.6 : 1.5;
              return GridView.count(
                crossAxisCount: cols,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: ratio,
                children: [
                  _AdminStatCard(
                    label: 'Total requêtes',
                    value: stats['total'].toString(),
                    icon: Icons.folder,
                    color: AppColors.primary,
                  ),
                  _AdminStatCard(
                    label: 'En attente',
                    value: stats['enAttente'].toString(),
                    icon: Icons.hourglass_empty,
                    color: AppColors.statusEnAttente,
                  ),
                  _AdminStatCard(
                    label: 'Approuvées',
                    value: stats['approuvees'].toString(),
                    icon: Icons.check_circle,
                    color: AppColors.statusApprouvee,
                  ),
                  _AdminStatCard(
                    label: 'Audiences',
                    value: stats['audiences'].toString(),
                    icon: Icons.event,
                    color: AppColors.statusAudience,
                  ),
                  _AdminStatCard(
                    label: 'Rejetées',
                    value: stats['rejetees'].toString(),
                    icon: Icons.cancel,
                    color: AppColors.statusRejetee,
                  ),
                  _AdminStatCard(
                    label: 'Juridictions',
                    value: jurProvider.juridictions.length.toString(),
                    icon: Icons.account_balance,
                    color: const Color(0xFF4A148C),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),

          // Graphique camembert
          if (stats['total']! > 0) ...[
            const Text(
              'Répartition par statut',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            _StatutPieChart(stats: stats),
            const SizedBox(height: 24),
          ],

          // Graphique barres par ordre juridictionnel
          if (reqProvider.requetes.isNotEmpty) ...[
            const Text(
              'Requêtes par ordre juridictionnel',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            _OrdreBarChart(requetes: reqProvider.requetes),
            const SizedBox(height: 24),
          ],

          // Barres juridictions
          const Text(
            'Juridictions enregistrées',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          ...OrdreJuridictionnel.values.map(
            (o) => _OrdreBar(
              ordre: o,
              count: jurProvider.parOrdreStats[o] ?? 0,
              total: jurProvider.juridictions.length,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJuridictions(JuridictionProvider provider) {
    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAjouterJuridiction(provider),
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding:
                  const EdgeInsets.only(top: 8, bottom: 80, left: 8, right: 8),
              itemCount: provider.juridictions.length,
              itemBuilder: (_, i) {
                final j = provider.juridictions[i];
                return _JuridictionTile(
                  juridiction: j,
                  onDelete: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Supprimer'),
                        content: Text('Supprimer "${j.nom}" ?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Annuler'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('Supprimer',
                                style:
                                    TextStyle(color: AppColors.secondary)),
                          ),
                        ],
                      ),
                    );
                    if (ok == true) {
                      try {
                        await provider.supprimer(j.id);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('"${j.nom}" supprimée'),
                              backgroundColor: AppColors.statusApprouvee,
                            ),
                          );
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content:
                                  Text('Erreur lors de la suppression'),
                              backgroundColor: AppColors.secondary,
                            ),
                          );
                        }
                      }
                    }
                  },
                );
              },
            ),
    );
  }

  Widget _buildRequetes(RequeteProvider provider) {
    return provider.isLoading
        ? const Center(child: CircularProgressIndicator())
        : ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: provider.requetes.length,
            itemBuilder: (_, i) {
              final r = provider.requetes[i];
              return ListTile(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AdminDetailRequeteScreen(requete: r),
                  ),
                ),
                leading: CircleAvatar(
                  backgroundColor: AppColors.primary.withOpacity(0.1),
                  child: Icon(Icons.folder,
                      color: AppColors.primary, size: 18),
                ),
                title: Text(r.titre,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w600)),
                subtitle: Text(
                  '${r.avocatNom} — ${r.juridictionNom}',
                  style: const TextStyle(fontSize: 11),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      r.statut.label,
                      style: TextStyle(
                        fontSize: 11,
                        color: _statutColor(r.statut.index),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.chevron_right,
                        size: 16, color: AppColors.textLight),
                  ],
                ),
              );
            },
          );
  }

  Color _statutColor(int i) {
    switch (i) {
      case 0:
        return AppColors.statusEnAttente;
      case 1:
        return AppColors.statusEnCours;
      case 2:
        return AppColors.statusApprouvee;
      case 3:
        return AppColors.statusRejetee;
      case 4:
        return AppColors.statusAudience;
      default:
        return AppColors.textSecondary;
    }
  }

  Widget _buildUtilisateurs() {
    final filtered = _roleFilter == null
        ? _users
        : _users.where((u) => u.role == _roleFilter).toList();

    return Column(
      children: [
        // Filtres par rôle
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _RoleFilterChip(
                  label: 'Tous (${_users.length})',
                  selected: _roleFilter == null,
                  onTap: () => setState(() => _roleFilter = null),
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                _RoleFilterChip(
                  label:
                      'Avocats (${_users.where((u) => u.role == UserRole.avocat).length})',
                  selected: _roleFilter == UserRole.avocat,
                  onTap: () => setState(() => _roleFilter = UserRole.avocat),
                  color: AppColors.civil,
                ),
                const SizedBox(width: 8),
                _RoleFilterChip(
                  label:
                      'Greffiers (${_users.where((u) => u.role == UserRole.greffier).length})',
                  selected: _roleFilter == UserRole.greffier,
                  onTap: () => setState(() => _roleFilter = UserRole.greffier),
                  color: AppColors.administratif,
                ),
                const SizedBox(width: 8),
                _RoleFilterChip(
                  label:
                      'Admins (${_users.where((u) => u.role == UserRole.admin).length})',
                  selected: _roleFilter == UserRole.admin,
                  onTap: () => setState(() => _roleFilter = UserRole.admin),
                  color: const Color(0xFF4A148C),
                ),
              ],
            ),
          ),
        ),
        const Divider(height: 1),

        // Liste
        Expanded(
          child: _usersLoading
              ? const Center(child: CircularProgressIndicator())
              : filtered.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.people_outline,
                              size: 48, color: AppColors.textLight),
                          const SizedBox(height: 8),
                          const Text(
                            'Aucun utilisateur',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: filtered.length,
                      itemBuilder: (_, i) {
                        final u = filtered[i];
                        final currentUid =
                            context.read<AuthProvider>().currentUser?.id;
                        return _UserTile(
                          user: u,
                          canDelete: u.id != currentUid,
                          onDelete: () async {
                            final ok = await showDialog<bool>(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: const Text('Supprimer l\'utilisateur'),
                                content: Text(
                                  'Supprimer le compte de "${u.fullName}" ?\n\n'
                                  'Note : cela supprime uniquement le profil Firestore.',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    child: const Text('Annuler'),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    child: const Text(
                                      'Supprimer',
                                      style: TextStyle(
                                          color: AppColors.secondary),
                                    ),
                                  ),
                                ],
                              ),
                            );
                            if (ok == true) {
                              await _firestoreService
                                  .supprimerUtilisateur(u.id);
                            }
                          },
                        );
                      },
                    ),
        ),
      ],
    );
  }

  void _showAjouterJuridiction(JuridictionProvider provider) {
    final nomCtrl = TextEditingController();
    final adresseCtrl = TextEditingController();
    final villeCtrl = TextEditingController();
    final telCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    OrdreJuridictionnel ordre = OrdreJuridictionnel.civil;
    DegreeJuridiction degree = DegreeJuridiction.premierDegre;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Ajouter une juridiction',
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                _TextField(ctrl: nomCtrl, hint: 'Nom de la juridiction'),
                const SizedBox(height: 10),
                _TextField(ctrl: adresseCtrl, hint: 'Adresse'),
                const SizedBox(height: 10),
                _TextField(ctrl: villeCtrl, hint: 'Ville'),
                const SizedBox(height: 10),
                _TextField(ctrl: telCtrl, hint: 'Téléphone'),
                const SizedBox(height: 10),
                _TextField(ctrl: emailCtrl, hint: 'Email'),
                const SizedBox(height: 10),
                DropdownButtonFormField<OrdreJuridictionnel>(
                  value: ordre,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Ordre juridictionnel',
                    isDense: true,
                  ),
                  items: OrdreJuridictionnel.values
                      .map((o) => DropdownMenuItem(
                          value: o, child: Text(o.shortLabel)))
                      .toList(),
                  onChanged: (v) =>
                      setModalState(() => ordre = v!),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<DegreeJuridiction>(
                  value: degree,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Degré',
                    isDense: true,
                  ),
                  items: DegreeJuridiction.values
                      .map((d) => DropdownMenuItem(
                          value: d, child: Text(d.label)))
                      .toList(),
                  onChanged: (v) =>
                      setModalState(() => degree = v!),
                ),
                const SizedBox(height: 16),
                AppButton(
                  label: 'Ajouter',
                  onPressed: () async {
                    if (nomCtrl.text.isEmpty || villeCtrl.text.isEmpty) {
                      return;
                    }
                    final j = JuridictionModel(
                      id: DataService.generateId(),
                      nom: nomCtrl.text,
                      adresse: adresseCtrl.text,
                      ville: villeCtrl.text,
                      ordre: ordre,
                      degree: degree,
                      telephone: telCtrl.text,
                      email: emailCtrl.text,
                    );
                    await provider.ajouter(j);
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AdminStatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _AdminStatCard(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final iconSize = w > 140 ? 24.0 : 18.0;
        final valueSize = w > 140 ? 26.0 : 20.0;
        final labelSize = w > 140 ? 11.0 : 9.0;
        final pad = w > 140 ? 14.0 : 10.0;
        return Container(
          padding: EdgeInsets.all(pad),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2))
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: iconSize),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                        fontSize: valueSize,
                        fontWeight: FontWeight.bold,
                        color: color),
                  ),
                  Text(
                    label,
                    style: TextStyle(
                        color: AppColors.textSecondary, fontSize: labelSize),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _OrdreBar extends StatelessWidget {
  final OrdreJuridictionnel ordre;
  final int count;
  final int total;

  const _OrdreBar(
      {required this.ordre, required this.count, required this.total});

  Color get color {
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

  @override
  Widget build(BuildContext context) {
    final pct = total == 0 ? 0.0 : count / total;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                ordre.shortLabel,
                style: TextStyle(
                    fontWeight: FontWeight.w600, color: color, fontSize: 13),
              ),
              Text(
                '$count juridiction(s)',
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct,
              backgroundColor: color.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation(color),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }
}

class _JuridictionTile extends StatelessWidget {
  final JuridictionModel juridiction;
  final VoidCallback onDelete;

  const _JuridictionTile(
      {required this.juridiction, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.primary.withOpacity(0.1),
          child: const Icon(Icons.account_balance,
              color: AppColors.primary, size: 18),
        ),
        title: Text(
          juridiction.nom,
          style:
              const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${juridiction.ordre.shortLabel} — ${juridiction.degree.label} — ${juridiction.ville}',
          style: const TextStyle(fontSize: 11),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: AppColors.secondary),
          onPressed: onDelete,
        ),
      ),
    );
  }
}

class _TextField extends StatelessWidget {
  final TextEditingController ctrl;
  final String hint;

  const _TextField({required this.ctrl, required this.hint});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: ctrl,
      decoration: InputDecoration(
        hintText: hint,
        border: const OutlineInputBorder(),
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
    );
  }
}

class _RoleFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color color;

  const _RoleFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? color : color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? color : color.withOpacity(0.3),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : color,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _StatutPieChart extends StatefulWidget {
  final Map<String, int> stats;
  const _StatutPieChart({required this.stats});

  @override
  State<_StatutPieChart> createState() => _StatutPieChartState();
}

class _StatutPieChartState extends State<_StatutPieChart> {
  int _touched = -1;

  static const _colors = [
    AppColors.statusEnAttente,
    AppColors.statusEnCours,
    AppColors.statusApprouvee,
    AppColors.statusRejetee,
    AppColors.statusAudience,
    AppColors.textSecondary,
  ];

  static const _labels = [
    'En attente',
    'En cours',
    'Approuvées',
    'Rejetées',
    'Audiences',
    'Clôturées',
  ];

  List<int> get _values => [
        widget.stats['enAttente'] ?? 0,
        widget.stats['enCours'] ?? 0,
        widget.stats['approuvees'] ?? 0,
        widget.stats['rejetees'] ?? 0,
        widget.stats['audiences'] ?? 0,
        widget.stats['cloturees'] ?? 0,
      ];

  @override
  Widget build(BuildContext context) {
    final values = _values;
    final total = values.fold(0, (a, b) => a + b);
    if (total == 0) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final pieSize = (constraints.maxWidth * 0.40).clamp(110.0, 200.0);
          return Row(
            children: [
              SizedBox(
                height: pieSize,
                width: pieSize,
                child: PieChart(
              PieChartData(
                pieTouchData: PieTouchData(
                  touchCallback: (FlTouchEvent event, pieTouchResponse) {
                    setState(() {
                      if (!event.isInterestedForInteractions ||
                          pieTouchResponse == null ||
                          pieTouchResponse.touchedSection == null) {
                        _touched = -1;
                      } else {
                        _touched = pieTouchResponse
                            .touchedSection!.touchedSectionIndex;
                      }
                    });
                  },
                ),
                sections: values.asMap().entries
                    .where((e) => e.value > 0)
                    .map((e) {
                  final isTouched = e.key == _touched;
                  final pct = (e.value / total * 100).toStringAsFixed(1);
                  return PieChartSectionData(
                    value: e.value.toDouble(),
                    color: _colors[e.key],
                    radius: isTouched ? 68 : 58,
                    title: isTouched ? '$pct%' : '',
                    titleStyle: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    borderSide: isTouched
                        ? const BorderSide(color: Colors.white, width: 2)
                        : BorderSide.none,
                  );
                }).toList(),
                sectionsSpace: 2,
                centerSpaceRadius: 28,
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: values.asMap().entries
                  .where((e) => e.value > 0)
                  .map((e) => _LegendItem(
                        color: _colors[e.key],
                        label: _labels[e.key],
                        count: e.value,
                        total: total,
                      ))
                  .toList(),
            ),
          ),
        ],
          );
        },
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final int count;
  final int total;
  const _LegendItem({
    required this.color,
    required this.label,
    required this.count,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final pct = total == 0 ? 0.0 : count / total * 100;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 11, color: AppColors.textPrimary),
            ),
          ),
          Text(
            '$count (${pct.toStringAsFixed(0)}%)',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _OrdreBarChart extends StatelessWidget {
  final List<RequeteModel> requetes;
  const _OrdreBarChart({required this.requetes});

  static const _ordreColors = [
    AppColors.civil,
    AppColors.administratif,
    AppColors.commercial,
    AppColors.penal,
    AppColors.constitutionnel,
  ];

  @override
  Widget build(BuildContext context) {
    final counts = OrdreJuridictionnel.values.map((o) {
      return requetes.where((r) => r.ordre == o).length.toDouble();
    }).toList();

    final maxVal = counts.fold(0.0, (a, b) => a > b ? a : b);
    if (maxVal == 0) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final chartHeight = (constraints.maxWidth * 0.38).clamp(120.0, 220.0);
          return Column(
        children: [
          SizedBox(
            height: chartHeight,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: (maxVal * 1.3).ceilToDouble(),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      return BarTooltipItem(
                        '${rod.toY.toInt()} requête(s)',
                        const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        const labels = ['Civil', 'Admin.', 'Com.', 'Pénal', 'Const.'];
                        return Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            labels[value.toInt()],
                            style: const TextStyle(
                              fontSize: 9,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      getTitlesWidget: (value, meta) {
                        if (value == meta.max) return const SizedBox.shrink();
                        return Text(
                          value.toInt().toString(),
                          style: const TextStyle(
                            fontSize: 9,
                            color: AppColors.textSecondary,
                          ),
                        );
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                gridData: const FlGridData(
                  drawVerticalLine: false,
                  horizontalInterval: 1,
                ),
                barGroups: counts.asMap().entries.map((e) {
                  return BarChartGroupData(
                    x: e.key,
                    barRods: [
                      BarChartRodData(
                        toY: e.value,
                        color: _ordreColors[e.key],
                        width: 24,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(6),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            alignment: WrapAlignment.center,
            children: OrdreJuridictionnel.values.asMap().entries.map((e) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _ordreColors[e.key],
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    e.value.shortLabel,
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
          );
        },
      ),
    );
  }
}

class _UserTile extends StatelessWidget {
  final UserModel user;
  final bool canDelete;
  final VoidCallback onDelete;

  const _UserTile({
    required this.user,
    required this.canDelete,
    required this.onDelete,
  });

  Color get _roleColor {
    switch (user.role) {
      case UserRole.avocat:
        return AppColors.civil;
      case UserRole.greffier:
        return AppColors.administratif;
      case UserRole.admin:
        return const Color(0xFF4A148C);
    }
  }

  IconData get _roleIcon {
    switch (user.role) {
      case UserRole.avocat:
        return Icons.gavel;
      case UserRole.greffier:
        return Icons.account_balance;
      case UserRole.admin:
        return Icons.admin_panel_settings;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _roleColor.withOpacity(0.12),
          child: Icon(_roleIcon, color: _roleColor, size: 20),
        ),
        title: Text(
          user.fullName,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(user.email,
                style: const TextStyle(fontSize: 11)),
            Row(
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 3),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: _roleColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    user.roleLabel,
                    style: TextStyle(
                      color: _roleColor,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  'Matricule: ${user.matricule}',
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 10),
                ),
              ],
            ),
          ],
        ),
        isThreeLine: true,
        trailing: canDelete
            ? IconButton(
                icon: const Icon(Icons.delete_outline,
                    color: AppColors.secondary, size: 20),
                onPressed: onDelete,
              )
            : const Tooltip(
                message: 'Compte courant',
                child: Icon(Icons.shield, color: AppColors.primary, size: 20),
              ),
      ),
    );
  }
}
