import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/models/requete_model.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/requete_provider.dart';
import '../../widgets/requete_card.dart';
import '../auth/profile_selection_screen.dart';
import '../profile/profile_screen.dart';
import 'calendrier_screen.dart';
import 'detail_requete_juridiction_screen.dart';

class JuridictionHomeScreen extends StatefulWidget {
  const JuridictionHomeScreen({super.key});

  @override
  State<JuridictionHomeScreen> createState() => _JuridictionHomeScreenState();
}

class _JuridictionHomeScreenState extends State<JuridictionHomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  RequeteStatut? _filtre;
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 4, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
    _searchCtrl.addListener(() {
      setState(() => _searchQuery = _searchCtrl.text.toLowerCase().trim());
    });
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _loadData() {
    final user = context.read<AuthProvider>().currentUser;
    if (user?.juridictionId != null) {
      context
          .read<RequeteProvider>()
          .chargerRequetesJuridiction(user!.juridictionId!);
    } else {
      context.read<RequeteProvider>().chargerToutesRequetes();
    }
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

  List<RequeteModel> _filteredRequetes(
      List<RequeteModel> all, RequeteStatut? statut) {
    var result = statut == null ? all : all.where((r) => r.statut == statut).toList();
    if (_searchQuery.isNotEmpty) {
      result = result.where((r) =>
          r.titre.toLowerCase().contains(_searchQuery) ||
          r.avocatNom.toLowerCase().contains(_searchQuery) ||
          r.numeroReference.toLowerCase().contains(_searchQuery) ||
          r.avocatMatricule.toLowerCase().contains(_searchQuery)).toList();
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final provider = context.watch<RequeteProvider>();
    final stats = provider.stats;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('FASO BÛÛDO'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadData,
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
          tabs: const [
            Tab(text: 'Tableau de bord'),
            Tab(text: 'Requêtes'),
            Tab(text: 'Audiences'),
            Tab(text: 'Calendrier'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _buildDashboard(user, stats),
          _buildRequetes(provider),
          _buildAudiences(provider),
          CalendrierScreen(requetes: provider.requetes),
        ],
      ),
    );
  }

  Widget _buildDashboard(user, Map<String, int> stats) {
    return RefreshIndicator(
      onRefresh: () async => _loadData(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // En-tête
          LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final avatarSize = w > 400 ? 56.0 : 44.0;
              final iconSize = w > 400 ? 28.0 : 22.0;
              final nameSize = w > 400 ? 16.0 : 14.0;
              final subSize = w > 400 ? 13.0 : 11.0;
              return Container(
                padding: EdgeInsets.all(w > 400 ? 20 : 14),
                decoration: BoxDecoration(
                  gradient: AppColors.headerGradient,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Container(
                      width: avatarSize,
                      height: avatarSize,
                      decoration: const BoxDecoration(
                        color: Colors.white24,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.account_balance,
                          color: Colors.white, size: iconSize),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.fullName ?? 'Greffier',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: nameSize,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            user?.matricule ?? '',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: subSize,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.white24,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              'Espace Juridiction',
                              style: TextStyle(
                                  color: Colors.white, fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 20),

          // Alertes
          if ((stats['enAttente'] ?? 0) > 0) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.statusEnAttente.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: AppColors.statusEnAttente.withOpacity(0.4)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.notifications_active,
                      color: AppColors.statusEnAttente, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${stats['enAttente']} requête(s) en attente de traitement',
                      style: const TextStyle(
                        color: AppColors.statusEnAttente,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() => _filtre = RequeteStatut.enAttente);
                      _tabCtrl.animateTo(1);
                    },
                    child: const Text('Voir'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Stats
          const Text(
            'Statistiques',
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
              final cols = w > 500 ? 6 : w > 350 ? 3 : 2;
              final ratio = w > 500 ? 1.4 : w > 350 ? 1.1 : 1.3;
              return GridView.count(
                crossAxisCount: cols,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: ratio,
                children: [
                  _MiniStat(
                      label: 'Total',
                      value: stats['total'].toString(),
                      color: AppColors.primary),
                  _MiniStat(
                      label: 'En attente',
                      value: stats['enAttente'].toString(),
                      color: AppColors.statusEnAttente),
                  _MiniStat(
                      label: 'Approuvées',
                      value: stats['approuvees'].toString(),
                      color: AppColors.statusApprouvee),
                  _MiniStat(
                      label: 'Rejetées',
                      value: stats['rejetees'].toString(),
                      color: AppColors.statusRejetee),
                  _MiniStat(
                      label: 'Audiences',
                      value: stats['audiences'].toString(),
                      color: AppColors.statusAudience),
                  _MiniStat(
                      label: 'Clôturées',
                      value: stats['cloturees'].toString(),
                      color: AppColors.textSecondary),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRequetes(RequeteProvider provider) {
    final filtrees = _filteredRequetes(provider.requetes, _filtre);

    return Column(
      children: [
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
          child: TextField(
            controller: _searchCtrl,
            decoration: InputDecoration(
              hintText: 'Rechercher par titre, avocat, référence...',
              hintStyle: const TextStyle(fontSize: 13, color: AppColors.textLight),
              prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.textSecondary),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.textLight.withOpacity(0.5)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.textLight.withOpacity(0.5)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.primary),
              ),
              filled: true,
              fillColor: AppColors.background,
            ),
          ),
        ),
        // Filtres
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterChip(
                  label: 'Toutes',
                  selected: _filtre == null,
                  onTap: () => setState(() => _filtre = null),
                ),
                const SizedBox(width: 6),
                _FilterChip(
                  label: 'En attente',
                  selected: _filtre == RequeteStatut.enAttente,
                  color: AppColors.statusEnAttente,
                  onTap: () => setState(() => _filtre = RequeteStatut.enAttente),
                ),
                const SizedBox(width: 6),
                _FilterChip(
                  label: 'Approuvées',
                  selected: _filtre == RequeteStatut.approuvee,
                  color: AppColors.statusApprouvee,
                  onTap: () => setState(() => _filtre = RequeteStatut.approuvee),
                ),
                const SizedBox(width: 6),
                _FilterChip(
                  label: 'Rejetées',
                  selected: _filtre == RequeteStatut.rejetee,
                  color: AppColors.statusRejetee,
                  onTap: () => setState(() => _filtre = RequeteStatut.rejetee),
                ),
                const SizedBox(width: 6),
                _FilterChip(
                  label: 'Clôturées',
                  selected: _filtre == RequeteStatut.cloturee,
                  color: AppColors.textSecondary,
                  onTap: () => setState(() => _filtre = RequeteStatut.cloturee),
                ),
              ],
            ),
          ),
        ),

        // Liste
        Expanded(
          child: provider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : filtrees.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search_off,
                              size: 56, color: AppColors.primary.withOpacity(0.3)),
                          const SizedBox(height: 12),
                          const Text(
                            'Aucun résultat',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                          if (_searchQuery.isNotEmpty || _filtre != null)
                            TextButton(
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() {
                                  _searchQuery = '';
                                  _filtre = null;
                                });
                              },
                              child: const Text('Effacer les filtres'),
                            ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: () async => _loadData(),
                      child: ListView.builder(
                        padding: const EdgeInsets.only(top: 8, bottom: 16),
                        itemCount: filtrees.length,
                        itemBuilder: (_, i) => RequeteCard(
                          requete: filtrees[i],
                          showAvocat: true,
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    DetailRequeteJuridictionScreen(
                                  requete: filtrees[i],
                                ),
                              ),
                            );
                            _loadData();
                          },
                        ),
                      ),
                    ),
        ),
      ],
    );
  }

  Widget _buildAudiences(RequeteProvider provider) {
    final audiences = provider.requetes
        .where((r) => r.statut == RequeteStatut.audienceProgrammee)
        .toList()
      ..sort((a, b) =>
          (a.dateAudience ?? DateTime.now())
              .compareTo(b.dateAudience ?? DateTime.now()));

    if (audiences.isEmpty) {
      final iconSize = MediaQuery.of(context).size.width > 400 ? 64.0 : 48.0;
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_available,
                size: iconSize, color: AppColors.textLight),
            const SizedBox(height: 12),
            const Text('Aucune audience programmée',
                style: TextStyle(color: AppColors.textSecondary),
                textAlign: TextAlign.center),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: audiences.length,
      itemBuilder: (_, i) {
        final r = audiences[i];
        return _AudienceCard(requete: r);
      },
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _MiniStat(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final valueSize = w > 90 ? 22.0 : 16.0;
        final labelSize = w > 90 ? 10.0 : 8.5;
        final pad = w > 90 ? 10.0 : 6.0;
        return Container(
          padding: EdgeInsets.all(pad),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 4,
                  offset: const Offset(0, 2))
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: valueSize,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                    color: AppColors.textSecondary, fontSize: labelSize),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color? color;
  final VoidCallback onTap;
  const _FilterChip(
      {required this.label,
      required this.selected,
      this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.primary;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? c : c.withOpacity(0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? c : c.withOpacity(0.3)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : c,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _AudienceCard extends StatelessWidget {
  final RequeteModel requete;
  const _AudienceCard({required this.requete});

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('dd/MM/yyyy', 'fr_FR');
    final w = MediaQuery.of(context).size.width;
    final iconBoxSize = w > 400 ? 56.0 : 44.0;
    final iconSize = w > 400 ? 28.0 : 22.0;
    final titleSize = w > 400 ? 14.0 : 12.0;
    final subSize = w > 400 ? 12.0 : 11.0;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(w > 400 ? 16 : 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: AppColors.statusAudience.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 2))
        ],
      ),
      child: Row(
        children: [
          Container(
            width: iconBoxSize,
            height: iconBoxSize,
            decoration: BoxDecoration(
              color: AppColors.statusAudience.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.event,
                color: AppColors.statusAudience, size: iconSize),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  requete.titre,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: titleSize,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  'Me ${requete.avocatNom}',
                  style: TextStyle(
                      color: AppColors.textSecondary, fontSize: subSize),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    const Icon(Icons.calendar_today,
                        size: 12, color: AppColors.statusAudience),
                    const SizedBox(width: 4),
                    Text(
                      requete.dateAudience != null
                          ? fmt.format(requete.dateAudience!)
                          : '-',
                      style: TextStyle(
                        color: AppColors.statusAudience,
                        fontSize: subSize,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (requete.salleAudience != null) ...[
                      Text(' — ',
                          style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: subSize)),
                      Expanded(
                        child: Text(
                          requete.salleAudience!,
                          style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: subSize),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

