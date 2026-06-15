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

  // ─── Juridictions initiales du Burkina Faso ──────────────────────────────
  // Source : Ministère de la Justice – www.justice.gov.bf
  // Ces données peuvent être mises à jour par l'administrateur via l'interface.

  static List<JuridictionModel> get defaultJuridictions => [
        // ── Ordre Civil ───────────────────────────────────────────────────
        JuridictionModel(
          id: 'jur-001',
          nom: 'Tribunal de Grande Instance de Ouagadougou',
          adresse: 'Avenue de la Nation, Secteur 1, Baskuy',
          ville: 'Ouagadougou',
          ordre: OrdreJuridictionnel.civil,
          degree: DegreeJuridiction.premierDegre,
          telephone: '+226 25 31 40 55',
          email: 'tgi.ouagadougou@justice.gov.bf',
        ),
        JuridictionModel(
          id: 'jur-002',
          nom: "Cour d'Appel de Ouagadougou",
          adresse: "Avenue de la Nation, Secteur 1, Baskuy",
          ville: 'Ouagadougou',
          ordre: OrdreJuridictionnel.civil,
          degree: DegreeJuridiction.secondDegre,
          telephone: '+226 25 31 55 72',
          email: 'cour.appel.ouagadougou@justice.gov.bf',
        ),
        JuridictionModel(
          id: 'jur-003',
          nom: 'Cour de Cassation',
          adresse: 'Avenue de la Nation, Secteur 1, Baskuy',
          ville: 'Ouagadougou',
          ordre: OrdreJuridictionnel.civil,
          degree: DegreeJuridiction.troisiemeDegre,
          telephone: '+226 25 33 24 22',
          email: 'cour.cassation@justice.gov.bf',
        ),
        // ── Ordre Administratif ───────────────────────────────────────────
        JuridictionModel(
          id: 'jur-004',
          nom: 'Tribunal Administratif de Ouagadougou',
          adresse: 'Avenue Babanguida, Secteur 4, Baskuy',
          ville: 'Ouagadougou',
          ordre: OrdreJuridictionnel.administratif,
          degree: DegreeJuridiction.premierDegre,
          telephone: '+226 25 33 07 25',
          email: 'tribunal.administratif@justice.gov.bf',
        ),
        JuridictionModel(
          id: 'jur-005',
          nom: "Conseil d'État",
          adresse: 'Avenue Babanguida, Secteur 4, Baskuy',
          ville: 'Ouagadougou',
          ordre: OrdreJuridictionnel.administratif,
          degree: DegreeJuridiction.secondDegre,
          telephone: '+226 25 33 07 26',
          email: 'conseil.etat@justice.gov.bf',
        ),
        // ── Ordre Commercial ──────────────────────────────────────────────
        JuridictionModel(
          id: 'jur-006',
          nom: 'Tribunal de Commerce de Ouagadougou',
          adresse: 'Avenue Kwamé Nkrumah, Secteur 2, Baskuy',
          ville: 'Ouagadougou',
          ordre: OrdreJuridictionnel.commercial,
          degree: DegreeJuridiction.premierDegre,
          telephone: '+226 25 31 09 72',
          email: 'tribunal.commerce.ouagadougou@justice.gov.bf',
        ),
        JuridictionModel(
          id: 'jur-007',
          nom: "Cour d'Appel – Chambre Commerciale",
          adresse: 'Avenue de la Nation, Secteur 1, Baskuy',
          ville: 'Ouagadougou',
          ordre: OrdreJuridictionnel.commercial,
          degree: DegreeJuridiction.secondDegre,
          telephone: '+226 25 31 55 72',
          email: 'chambre.commerciale.ouagadougou@justice.gov.bf',
        ),
        // ── Ordre Pénal ───────────────────────────────────────────────────
        JuridictionModel(
          id: 'jur-008',
          nom: 'Tribunal Correctionnel de Ouagadougou',
          adresse: 'Avenue de la Nation, Secteur 1, Baskuy',
          ville: 'Ouagadougou',
          ordre: OrdreJuridictionnel.penal,
          degree: DegreeJuridiction.premierDegre,
          telephone: '+226 25 31 40 55',
          email: 'tribunal.correctionnel.ouagadougou@justice.gov.bf',
        ),
        JuridictionModel(
          id: 'jur-009',
          nom: "Cour d'Appel – Chambre Criminelle",
          adresse: 'Avenue de la Nation, Secteur 1, Baskuy',
          ville: 'Ouagadougou',
          ordre: OrdreJuridictionnel.penal,
          degree: DegreeJuridiction.secondDegre,
          telephone: '+226 25 31 55 72',
          email: 'chambre.criminelle.ouagadougou@justice.gov.bf',
        ),
        // ── Ordre Constitutionnel ─────────────────────────────────────────
        JuridictionModel(
          id: 'jur-010',
          nom: 'Conseil Constitutionnel',
          adresse: 'Avenue de la Résistance du 17 mai, Secteur 1',
          ville: 'Ouagadougou',
          ordre: OrdreJuridictionnel.constitutionnel,
          degree: DegreeJuridiction.premierDegre,
          telephone: '+226 25 30 09 66',
          email: 'info@conseil-constitutionnel.bf',
        ),
      ];
}
