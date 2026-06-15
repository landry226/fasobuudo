import 'package:uuid/uuid.dart';
import '../models/juridiction_model.dart';

/// Utilitaires statiques conservés après la migration Firebase.
/// La persistance des données est désormais gérée par FirestoreService et AuthService.
class DataService {
  static const _uuid = Uuid();

  static String generateId() => _uuid.v4();

  static String generateNumeroReference() {
    final now = DateTime.now();
    return 'FB-${now.year}-${now.millisecondsSinceEpoch.toString().substring(8)}';
  }

  /// No-op conservé pour compatibilité avec SplashScreen.
  /// L'initialisation des données est désormais déléguée à FirestoreService.initJuridictions().
  static Future<void> initializeData() async {}

  // ─── Juridictions par défaut ─────────────────────────────────────────────

  static List<JuridictionModel> get defaultJuridictions => [
        // Civil
        JuridictionModel(
          id: 'jur-001',
          nom: 'Tribunal de Grande Instance de Ouagadougou',
          adresse: "Avenue de l'Indépendance, Ouagadougou",
          ville: 'Ouagadougou',
          ordre: OrdreJuridictionnel.civil,
          degree: DegreeJuridiction.premierDegre,
          telephone: '+226 25 30 60 00',
          email: 'tgi.ouaga@justice.bf',
        ),
        JuridictionModel(
          id: 'jur-002',
          nom: "Cour d'Appel de Ouagadougou",
          adresse: "Avenue de l'Indépendance, Ouagadougou",
          ville: 'Ouagadougou',
          ordre: OrdreJuridictionnel.civil,
          degree: DegreeJuridiction.secondDegre,
          telephone: '+226 25 30 61 00',
          email: 'ca.ouaga@justice.bf',
        ),
        JuridictionModel(
          id: 'jur-003',
          nom: 'Cour de Cassation',
          adresse: "Avenue de l'Indépendance, Ouagadougou",
          ville: 'Ouagadougou',
          ordre: OrdreJuridictionnel.civil,
          degree: DegreeJuridiction.troisiemeDegre,
          telephone: '+226 25 30 62 00',
          email: 'cassation@justice.bf',
        ),
        // Administratif
        JuridictionModel(
          id: 'jur-004',
          nom: 'Tribunal Administratif de Ouagadougou',
          adresse: 'Boulevard Charles de Gaulle, Ouagadougou',
          ville: 'Ouagadougou',
          ordre: OrdreJuridictionnel.administratif,
          degree: DegreeJuridiction.premierDegre,
          telephone: '+226 25 30 63 00',
          email: 'ta.ouaga@justice.bf',
        ),
        JuridictionModel(
          id: 'jur-005',
          nom: "Conseil d'État",
          adresse: 'Boulevard Charles de Gaulle, Ouagadougou',
          ville: 'Ouagadougou',
          ordre: OrdreJuridictionnel.administratif,
          degree: DegreeJuridiction.secondDegre,
          telephone: '+226 25 30 64 00',
          email: 'conseil.etat@justice.bf',
        ),
        // Commercial
        JuridictionModel(
          id: 'jur-006',
          nom: 'Tribunal de Commerce de Ouagadougou',
          adresse: "Avenue Kwamé Nkrumah, Ouagadougou",
          ville: 'Ouagadougou',
          ordre: OrdreJuridictionnel.commercial,
          degree: DegreeJuridiction.premierDegre,
          telephone: '+226 25 30 65 00',
          email: 'tc.ouaga@justice.bf',
        ),
        JuridictionModel(
          id: 'jur-007',
          nom: "Cour d'Appel - Chambre Commerciale",
          adresse: "Avenue Kwamé Nkrumah, Ouagadougou",
          ville: 'Ouagadougou',
          ordre: OrdreJuridictionnel.commercial,
          degree: DegreeJuridiction.secondDegre,
          telephone: '+226 25 30 66 00',
          email: 'ca.commerce@justice.bf',
        ),
        // Pénal
        JuridictionModel(
          id: 'jur-008',
          nom: 'Tribunal Correctionnel de Ouagadougou',
          adresse: "Avenue de l'Indépendance, Ouagadougou",
          ville: 'Ouagadougou',
          ordre: OrdreJuridictionnel.penal,
          degree: DegreeJuridiction.premierDegre,
          telephone: '+226 25 30 67 00',
          email: 'tc.penal@justice.bf',
        ),
        JuridictionModel(
          id: 'jur-009',
          nom: "Cour d'Appel - Chambre Criminelle",
          adresse: "Avenue de l'Indépendance, Ouagadougou",
          ville: 'Ouagadougou',
          ordre: OrdreJuridictionnel.penal,
          degree: DegreeJuridiction.secondDegre,
          telephone: '+226 25 30 68 00',
          email: 'ca.penal@justice.bf',
        ),
        // Constitutionnel
        JuridictionModel(
          id: 'jur-010',
          nom: 'Conseil Constitutionnel',
          adresse: "Avenue de la Résistance, Ouagadougou",
          ville: 'Ouagadougou',
          ordre: OrdreJuridictionnel.constitutionnel,
          degree: DegreeJuridiction.premierDegre,
          telephone: '+226 25 30 69 00',
          email: 'conseil.constitutionnel@justice.bf',
        ),
      ];
}
