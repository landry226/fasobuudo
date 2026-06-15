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
import 'nouvelle_requete_screen.dart';
import 'detail_requete_screen.dart';

class AvocatHomeScreen extends StatefulWidget {
  const AvocatHomeScreen({super.key});

  @override
  State<AvocatHomeScreen> createState() => _AvocatHomeScreenState();
}

class _AvocatHomeScreenState extends State<AvocatHomeScreen> {
  int _selectedTab = 0;
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';
  RequeteStatut? _filtreStatut;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
    _searchCtrl.addListener(() {
      setState(() => _searchQuery = _searchCtrl.text.toLowerCase().trim());
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _loadData() {
    final user = context.read<AuthProvider>().currentUser;
    if (user != null) {
      context.read<RequeteProvider>().chargerRequetesAvocat(user.id);
    }
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Déconnexion'),
        content: const Text('Voulez-vous vous déconnecter ?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Déconnecter',
                  style: TextStyle(color: AppColors.secondary))),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await context.read<AuthProvider>().logout();
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const ProfileSelectionScreen()),
        (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final provider = context.watch<RequeteProvider>();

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
      ),
      body: _selectedTab == 0
          ? _buildDashboard(user, provider)
          : _buildMesRequetes(provider),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => const NouvelleRequeteScreen()),
          );
          if (result == true) _loadData();
        },
        icon: const Icon(Icons.add),
        label: const Text('Nouvelle requête'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedTab,
        onTap: (i) => setState(() => _selectedTab = i),
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Tableau de bord',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.folder_open),
            label: 'Mes requêtes',
          ),
        ],
      ),
    );
  }

  Widget _buildDashboard(user, RequeteProvider provider) {
    final stats = provider.stats;
    final fmt = DateFormat('EEEE d MMMM yyyy', 'fr_FR');

    return RefreshIndicator(
      onRefresh: () async => _loadData(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // En-tête utilisateur
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppColors.headerGradient,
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
                  child: const Icon(Icons.gavel, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Me ${user?.fullName ?? ''}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        user?.matricule ?? '',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        fmt.format(DateTime.now()),
                        style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Cartes statistiques
          const Text(
            'Vue d\'ensemble',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.6,
            children: [
              _StatCard(
                label: 'Total',
                value: stats['total'].toString(),
                icon: Icons.folder,
                color: AppColors.primary,
              ),
              _StatCard(
                label: 'En attente',
                value: stats['enAttente'].toString(),
                icon: Icons.hourglass_empty,
                color: AppColors.statusEnAttente,
              ),
              _StatCard(
                label: 'Approuvées',
                value: stats['approuvees'].toString(),
                icon: Icons.check_circle,
                color: AppColors.statusApprouvee,
              ),
              _StatCard(
                label: 'Audiences',
                value: stats['audiences'].toString(),
                icon: Icons.event,
                color: AppColors.statusAudience,
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Prochaines audiences
          if (provider.requetesAvecAudience.isNotEmpty) ...[
            const Text(
              'Prochaines audiences',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            ...provider.requetesAvecAudience
                .take(3)
                .map(
                  (r) => _AudienceItem(requete: r),
                ),
            const SizedBox(height: 20),
          ],

          // Dernières requêtes
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Dernières requêtes',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: AppColors.textPrimary,
                ),
              ),
              if (provider.requetes.length > 3)
                TextButton(
                  onPressed: () => setState(() => _selectedTab = 1),
                  child: const Text('Tout voir'),
                ),
            ],
          ),
          const SizedBox(height: 4),
          if (provider.isLoading)
            const Center(child: CircularProgressIndicator())
          else if (provider.requetes.isEmpty)
            _EmptyState(
              onTap: () async {
                final r = await Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const NouvelleRequeteScreen()),
                );
                if (r == true) _loadData();
              },
            )
          else
            ...provider.requetes.take(3).map(
                  (r) => RequeteCard(
                    requete: r,
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => DetailRequeteScreen(requete: r)),
                      );
                      _loadData();
                    },
                  ),
                ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  List<RequeteModel> _applyFilters(List<RequeteModel> all) {
    var result = all;
    if (_filtreStatut != null) {
      result = result.where((r) => r.statut == _filtreStatut).toList();
    }
    if (_searchQuery.isNotEmpty) {
      result = result.where((r) =>
          r.titre.toLowerCase().contains(_searchQuery) ||
          r.numeroReference.toLowerCase().contains(_searchQuery) ||
          r.juridictionNom.toLowerCase().contains(_searchQuery) ||
          r.description.toLowerCase().contains(_searchQuery)).toList();
    }
    return result;
  }

  Widget _buildMesRequetes(RequeteProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    final filtrees = _applyFilters(provider.requetes);
    return Column(
      children: [
        // Barre de recherche
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
          child: TextField(
            controller: _searchCtrl,
            decoration: InputDecoration(
              hintText: 'Rechercher par titre, référence, juridiction...',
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
        // Filtres par statut
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _StatutChip(
                  label: 'Toutes',
                  selected: _filtreStatut == null,
                  color: AppColors.primary,
                  onTap: () => setState(() => _filtreStatut = null),
                ),
                const SizedBox(width: 6),
                _StatutChip(
                  label: 'En attente',
                  selected: _filtreStatut == RequeteStatut.enAttente,
                  color: AppColors.statusEnAttente,
                  onTap: () => setState(() => _filtreStatut = RequeteStatut.enAttente),
                ),
                const SizedBox(width: 6),
                _StatutChip(
                  label: 'En cours',
                  selected: _filtreStatut == RequeteStatut.enCours,
                  color: AppColors.statusEnCours,
                  onTap: () => setState(() => _filtreStatut = RequeteStatut.enCours),
                ),
                const SizedBox(width: 6),
                _StatutChip(
                  label: 'Approuvées',
                  selected: _filtreStatut == RequeteStatut.approuvee,
                  color: AppColors.statusApprouvee,
                  onTap: () => setState(() => _filtreStatut = RequeteStatut.approuvee),
                ),
                const SizedBox(width: 6),
                _StatutChip(
                  label: 'Audiences',
                  selected: _filtreStatut == RequeteStatut.audienceProgrammee,
                  color: AppColors.statusAudience,
                  onTap: () => setState(() => _filtreStatut = RequeteStatut.audienceProgrammee),
                ),
                const SizedBox(width: 6),
                _StatutChip(
                  label: 'Rejetées',
                  selected: _filtreStatut == RequeteStatut.rejetee,
                  color: AppColors.statusRejetee,
                  onTap: () => setState(() => _filtreStatut = RequeteStatut.rejetee),
                ),
              ],
            ),
          ),
        ),
        const Divider(height: 1),
        // Liste filtrée
        Expanded(
          child: provider.requetes.isEmpty
              ? _EmptyState(
                  onTap: () async {
                    final r = await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const NouvelleRequeteScreen()),
                    );
                    if (r == true) _loadData();
                  },
                )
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
                            style: TextStyle(color: AppColors.textSecondary, fontSize: 15),
                          ),
                          const SizedBox(height: 6),
                          TextButton(
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() {
                                _searchQuery = '';
                                _filtreStatut = null;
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
                        itemCount: filtrees.length,
                        padding: const EdgeInsets.only(top: 8, bottom: 80),
                        itemBuilder: (_, i) => RequeteCard(
                          requete: filtrees[i],
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DetailRequeteScreen(requete: filtrees[i]),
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
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AudienceItem extends StatelessWidget {
  final RequeteModel requete;
  const _AudienceItem({required this.requete});

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('dd/MM/yyyy', 'fr_FR');
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.statusAudience.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: AppColors.statusAudience.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.event, color: AppColors.statusAudience, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  requete.titre,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${requete.salleAudience ?? 'Salle non précisée'} — ${fmt.format(requete.dateAudience!)}',
                  style: const TextStyle(
                      color: AppColors.statusAudience,
                      fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatutChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;
  const _StatutChip(
      {required this.label,
      required this.selected,
      required this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? color : color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? color : color.withOpacity(0.3)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : color,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onTap;
  const _EmptyState({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          children: [
            Icon(Icons.folder_open,
                size: 72, color: AppColors.primary.withOpacity(0.3)),
            const SizedBox(height: 16),
            const Text(
              'Aucune requête pour l\'instant',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: onTap,
              icon: const Icon(Icons.add),
              label: const Text('Déposer une requête'),
            ),
          ],
        ),
      ),
    );
  }
}
