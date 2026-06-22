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

  // ─── Juridictions du Burkina Faso ────────────────────────────────────────
  // Source : Ministère de la Justice – www.justice.gov.bf
  // Couverture : 13 régions, toutes les juridictions civiles, administratives,
  // commerciales, pénales et constitutionnelles actives.
  // Ces données peuvent être mises à jour par l'administrateur via l'interface.

  static List<JuridictionModel> get defaultJuridictions => [

    // ════════════════════════════════════════════════════════════════════════
    // ORDRE CIVIL
    // ════════════════════════════════════════════════════════════════════════

    // ── 1er Degré : Tribunaux de Grande Instance ──────────────────────────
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
      id: 'jur-011',
      nom: 'Tribunal de Grande Instance de Bobo-Dioulasso',
      adresse: 'Avenue de la Révolution, Secteur 3, Sarfalao',
      ville: 'Bobo-Dioulasso',
      ordre: OrdreJuridictionnel.civil,
      degree: DegreeJuridiction.premierDegre,
      telephone: '+226 20 97 23 45',
      email: 'tgi.bobo@justice.gov.bf',
    ),
    JuridictionModel(
      id: 'jur-012',
      nom: 'Tribunal de Grande Instance de Koudougou',
      adresse: 'Avenue Naba Wobgo, Centre-ville',
      ville: 'Koudougou',
      ordre: OrdreJuridictionnel.civil,
      degree: DegreeJuridiction.premierDegre,
      telephone: '+226 25 44 11 22',
      email: 'tgi.koudougou@justice.gov.bf',
    ),
    JuridictionModel(
      id: 'jur-013',
      nom: 'Tribunal de Grande Instance de Ouahigouya',
      adresse: 'Avenue de la Résistance, Centre-ville',
      ville: 'Ouahigouya',
      ordre: OrdreJuridictionnel.civil,
      degree: DegreeJuridiction.premierDegre,
      telephone: '+226 24 55 10 33',
      email: 'tgi.ouahigouya@justice.gov.bf',
    ),
    JuridictionModel(
      id: 'jur-014',
      nom: 'Tribunal de Grande Instance de Kaya',
      adresse: 'Boulevard de l\'Indépendance, Centre-ville',
      ville: 'Kaya',
      ordre: OrdreJuridictionnel.civil,
      degree: DegreeJuridiction.premierDegre,
      telephone: '+226 24 47 02 15',
      email: 'tgi.kaya@justice.gov.bf',
    ),
    JuridictionModel(
      id: 'jur-015',
      nom: 'Tribunal de Grande Instance de Tenkodogo',
      adresse: 'Avenue du 11 Décembre, Centre-ville',
      ville: 'Tenkodogo',
      ordre: OrdreJuridictionnel.civil,
      degree: DegreeJuridiction.premierDegre,
      telephone: '+226 24 70 05 18',
      email: 'tgi.tenkodogo@justice.gov.bf',
    ),
    JuridictionModel(
      id: 'jur-016',
      nom: 'Tribunal de Grande Instance de Fada N\'Gourma',
      adresse: 'Avenue de la Justice, Centre-ville',
      ville: 'Fada N\'Gourma',
      ordre: OrdreJuridictionnel.civil,
      degree: DegreeJuridiction.premierDegre,
      telephone: '+226 24 77 00 44',
      email: 'tgi.fada@justice.gov.bf',
    ),
    JuridictionModel(
      id: 'jur-017',
      nom: 'Tribunal de Grande Instance de Dédougou',
      adresse: 'Avenue du Gouverneur, Centre-ville',
      ville: 'Dédougou',
      ordre: OrdreJuridictionnel.civil,
      degree: DegreeJuridiction.premierDegre,
      telephone: '+226 24 52 10 60',
      email: 'tgi.dedougou@justice.gov.bf',
    ),
    JuridictionModel(
      id: 'jur-018',
      nom: 'Tribunal de Grande Instance de Banfora',
      adresse: 'Avenue de l\'Indépendance, Centre-ville',
      ville: 'Banfora',
      ordre: OrdreJuridictionnel.civil,
      degree: DegreeJuridiction.premierDegre,
      telephone: '+226 20 91 05 77',
      email: 'tgi.banfora@justice.gov.bf',
    ),
    JuridictionModel(
      id: 'jur-019',
      nom: 'Tribunal de Grande Instance de Manga',
      adresse: 'Avenue Naba Sigri, Centre-ville',
      ville: 'Manga',
      ordre: OrdreJuridictionnel.civil,
      degree: DegreeJuridiction.premierDegre,
      telephone: '+226 24 44 02 38',
      email: 'tgi.manga@justice.gov.bf',
    ),
    JuridictionModel(
      id: 'jur-020',
      nom: 'Tribunal de Grande Instance de Ziniaré',
      adresse: 'Avenue du Plateau-Central, Centre-ville',
      ville: 'Ziniaré',
      ordre: OrdreJuridictionnel.civil,
      degree: DegreeJuridiction.premierDegre,
      telephone: '+226 25 30 85 12',
      email: 'tgi.ziniare@justice.gov.bf',
    ),
    JuridictionModel(
      id: 'jur-021',
      nom: 'Tribunal de Grande Instance de Dori',
      adresse: 'Avenue de la Sirba, Centre-ville',
      ville: 'Dori',
      ordre: OrdreJuridictionnel.civil,
      degree: DegreeJuridiction.premierDegre,
      telephone: '+226 24 46 00 27',
      email: 'tgi.dori@justice.gov.bf',
    ),
    JuridictionModel(
      id: 'jur-022',
      nom: 'Tribunal de Grande Instance de Gaoua',
      adresse: 'Avenue de la Nation, Centre-ville',
      ville: 'Gaoua',
      ordre: OrdreJuridictionnel.civil,
      degree: DegreeJuridiction.premierDegre,
      telephone: '+226 24 65 01 53',
      email: 'tgi.gaoua@justice.gov.bf',
    ),

    // ── 2ème Degré : Cours d'Appel ────────────────────────────────────────
    JuridictionModel(
      id: 'jur-002',
      nom: 'Cour d\'Appel de Ouagadougou',
      adresse: 'Avenue de la Nation, Secteur 1, Baskuy',
      ville: 'Ouagadougou',
      ordre: OrdreJuridictionnel.civil,
      degree: DegreeJuridiction.secondDegre,
      telephone: '+226 25 31 55 72',
      email: 'cour.appel.ouagadougou@justice.gov.bf',
    ),
    JuridictionModel(
      id: 'jur-023',
      nom: 'Cour d\'Appel de Bobo-Dioulasso',
      adresse: 'Avenue de la Révolution, Secteur 3, Sarfalao',
      ville: 'Bobo-Dioulasso',
      ordre: OrdreJuridictionnel.civil,
      degree: DegreeJuridiction.secondDegre,
      telephone: '+226 20 97 30 10',
      email: 'cour.appel.bobo@justice.gov.bf',
    ),

    // ── 3ème Degré : Cour de Cassation ────────────────────────────────────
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

    // ════════════════════════════════════════════════════════════════════════
    // ORDRE ADMINISTRATIF
    // ════════════════════════════════════════════════════════════════════════

    // ── 1er Degré : Tribunaux Administratifs ──────────────────────────────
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
      id: 'jur-024',
      nom: 'Tribunal Administratif de Bobo-Dioulasso',
      adresse: 'Avenue de la Révolution, Secteur 2, Sarfalao',
      ville: 'Bobo-Dioulasso',
      ordre: OrdreJuridictionnel.administratif,
      degree: DegreeJuridiction.premierDegre,
      telephone: '+226 20 97 24 80',
      email: 'tribunal.administratif.bobo@justice.gov.bf',
    ),

    // ── 2ème Degré : Conseil d'État ───────────────────────────────────────
    JuridictionModel(
      id: 'jur-005',
      nom: 'Conseil d\'État',
      adresse: 'Avenue Babanguida, Secteur 4, Baskuy',
      ville: 'Ouagadougou',
      ordre: OrdreJuridictionnel.administratif,
      degree: DegreeJuridiction.secondDegre,
      telephone: '+226 25 33 07 26',
      email: 'conseil.etat@justice.gov.bf',
    ),

    // ════════════════════════════════════════════════════════════════════════
    // ORDRE COMMERCIAL
    // ════════════════════════════════════════════════════════════════════════

    // ── 1er Degré : Tribunaux de Commerce ─────────────────────────────────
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
      id: 'jur-025',
      nom: 'Tribunal de Commerce de Bobo-Dioulasso',
      adresse: 'Avenue Dioulassoba, Secteur 1, Dioulassoba',
      ville: 'Bobo-Dioulasso',
      ordre: OrdreJuridictionnel.commercial,
      degree: DegreeJuridiction.premierDegre,
      telephone: '+226 20 97 18 63',
      email: 'tribunal.commerce.bobo@justice.gov.bf',
    ),

    // ── 2ème Degré : Cours d'Appel – Chambres Commerciales ───────────────
    JuridictionModel(
      id: 'jur-007',
      nom: 'Cour d\'Appel – Chambre Commerciale de Ouagadougou',
      adresse: 'Avenue de la Nation, Secteur 1, Baskuy',
      ville: 'Ouagadougou',
      ordre: OrdreJuridictionnel.commercial,
      degree: DegreeJuridiction.secondDegre,
      telephone: '+226 25 31 55 72',
      email: 'chambre.commerciale.ouagadougou@justice.gov.bf',
    ),
    JuridictionModel(
      id: 'jur-026',
      nom: 'Cour d\'Appel – Chambre Commerciale de Bobo-Dioulasso',
      adresse: 'Avenue de la Révolution, Secteur 3, Sarfalao',
      ville: 'Bobo-Dioulasso',
      ordre: OrdreJuridictionnel.commercial,
      degree: DegreeJuridiction.secondDegre,
      telephone: '+226 20 97 30 10',
      email: 'chambre.commerciale.bobo@justice.gov.bf',
    ),

    // ── 3ème Degré : Cour de Cassation – Chambre Commerciale ─────────────
    JuridictionModel(
      id: 'jur-027',
      nom: 'Cour de Cassation – Chambre Commerciale',
      adresse: 'Avenue de la Nation, Secteur 1, Baskuy',
      ville: 'Ouagadougou',
      ordre: OrdreJuridictionnel.commercial,
      degree: DegreeJuridiction.troisiemeDegre,
      telephone: '+226 25 33 24 22',
      email: 'chambre.commerciale.cassation@justice.gov.bf',
    ),

    // ════════════════════════════════════════════════════════════════════════
    // ORDRE PÉNAL
    // ════════════════════════════════════════════════════════════════════════

    // ── 1er Degré : Tribunaux Correctionnels ──────────────────────────────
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
      id: 'jur-028',
      nom: 'Tribunal Correctionnel de Bobo-Dioulasso',
      adresse: 'Avenue de la Révolution, Secteur 3, Sarfalao',
      ville: 'Bobo-Dioulasso',
      ordre: OrdreJuridictionnel.penal,
      degree: DegreeJuridiction.premierDegre,
      telephone: '+226 20 97 23 45',
      email: 'tribunal.correctionnel.bobo@justice.gov.bf',
    ),
    JuridictionModel(
      id: 'jur-029',
      nom: 'Tribunal Correctionnel de Koudougou',
      adresse: 'Avenue Naba Wobgo, Centre-ville',
      ville: 'Koudougou',
      ordre: OrdreJuridictionnel.penal,
      degree: DegreeJuridiction.premierDegre,
      telephone: '+226 25 44 11 22',
      email: 'tribunal.correctionnel.koudougou@justice.gov.bf',
    ),
    JuridictionModel(
      id: 'jur-030',
      nom: 'Tribunal Correctionnel de Ouahigouya',
      adresse: 'Avenue de la Résistance, Centre-ville',
      ville: 'Ouahigouya',
      ordre: OrdreJuridictionnel.penal,
      degree: DegreeJuridiction.premierDegre,
      telephone: '+226 24 55 10 33',
      email: 'tribunal.correctionnel.ouahigouya@justice.gov.bf',
    ),
    JuridictionModel(
      id: 'jur-031',
      nom: 'Tribunal Correctionnel de Kaya',
      adresse: 'Boulevard de l\'Indépendance, Centre-ville',
      ville: 'Kaya',
      ordre: OrdreJuridictionnel.penal,
      degree: DegreeJuridiction.premierDegre,
      telephone: '+226 24 47 02 15',
      email: 'tribunal.correctionnel.kaya@justice.gov.bf',
    ),
    JuridictionModel(
      id: 'jur-032',
      nom: 'Tribunal Correctionnel de Tenkodogo',
      adresse: 'Avenue du 11 Décembre, Centre-ville',
      ville: 'Tenkodogo',
      ordre: OrdreJuridictionnel.penal,
      degree: DegreeJuridiction.premierDegre,
      telephone: '+226 24 70 05 18',
      email: 'tribunal.correctionnel.tenkodogo@justice.gov.bf',
    ),
    JuridictionModel(
      id: 'jur-033',
      nom: 'Tribunal Correctionnel de Fada N\'Gourma',
      adresse: 'Avenue de la Justice, Centre-ville',
      ville: 'Fada N\'Gourma',
      ordre: OrdreJuridictionnel.penal,
      degree: DegreeJuridiction.premierDegre,
      telephone: '+226 24 77 00 44',
      email: 'tribunal.correctionnel.fada@justice.gov.bf',
    ),
    JuridictionModel(
      id: 'jur-034',
      nom: 'Tribunal Correctionnel de Dédougou',
      adresse: 'Avenue du Gouverneur, Centre-ville',
      ville: 'Dédougou',
      ordre: OrdreJuridictionnel.penal,
      degree: DegreeJuridiction.premierDegre,
      telephone: '+226 24 52 10 60',
      email: 'tribunal.correctionnel.dedougou@justice.gov.bf',
    ),
    JuridictionModel(
      id: 'jur-035',
      nom: 'Tribunal Correctionnel de Banfora',
      adresse: 'Avenue de l\'Indépendance, Centre-ville',
      ville: 'Banfora',
      ordre: OrdreJuridictionnel.penal,
      degree: DegreeJuridiction.premierDegre,
      telephone: '+226 20 91 05 77',
      email: 'tribunal.correctionnel.banfora@justice.gov.bf',
    ),
    JuridictionModel(
      id: 'jur-036',
      nom: 'Tribunal Correctionnel de Manga',
      adresse: 'Avenue Naba Sigri, Centre-ville',
      ville: 'Manga',
      ordre: OrdreJuridictionnel.penal,
      degree: DegreeJuridiction.premierDegre,
      telephone: '+226 24 44 02 38',
      email: 'tribunal.correctionnel.manga@justice.gov.bf',
    ),
    JuridictionModel(
      id: 'jur-037',
      nom: 'Tribunal Correctionnel de Ziniaré',
      adresse: 'Avenue du Plateau-Central, Centre-ville',
      ville: 'Ziniaré',
      ordre: OrdreJuridictionnel.penal,
      degree: DegreeJuridiction.premierDegre,
      telephone: '+226 25 30 85 12',
      email: 'tribunal.correctionnel.ziniare@justice.gov.bf',
    ),
    JuridictionModel(
      id: 'jur-038',
      nom: 'Tribunal Correctionnel de Dori',
      adresse: 'Avenue de la Sirba, Centre-ville',
      ville: 'Dori',
      ordre: OrdreJuridictionnel.penal,
      degree: DegreeJuridiction.premierDegre,
      telephone: '+226 24 46 00 27',
      email: 'tribunal.correctionnel.dori@justice.gov.bf',
    ),
    JuridictionModel(
      id: 'jur-039',
      nom: 'Tribunal Correctionnel de Gaoua',
      adresse: 'Avenue de la Nation, Centre-ville',
      ville: 'Gaoua',
      ordre: OrdreJuridictionnel.penal,
      degree: DegreeJuridiction.premierDegre,
      telephone: '+226 24 65 01 53',
      email: 'tribunal.correctionnel.gaoua@justice.gov.bf',
    ),

    // ── 2ème Degré : Cours d'Appel – Chambres Criminelles ────────────────
    JuridictionModel(
      id: 'jur-009',
      nom: 'Cour d\'Appel – Chambre Criminelle de Ouagadougou',
      adresse: 'Avenue de la Nation, Secteur 1, Baskuy',
      ville: 'Ouagadougou',
      ordre: OrdreJuridictionnel.penal,
      degree: DegreeJuridiction.secondDegre,
      telephone: '+226 25 31 55 72',
      email: 'chambre.criminelle.ouagadougou@justice.gov.bf',
    ),
    JuridictionModel(
      id: 'jur-040',
      nom: 'Cour d\'Appel – Chambre Criminelle de Bobo-Dioulasso',
      adresse: 'Avenue de la Révolution, Secteur 3, Sarfalao',
      ville: 'Bobo-Dioulasso',
      ordre: OrdreJuridictionnel.penal,
      degree: DegreeJuridiction.secondDegre,
      telephone: '+226 20 97 30 10',
      email: 'chambre.criminelle.bobo@justice.gov.bf',
    ),

    // ── 3ème Degré : Cour de Cassation – Chambre Pénale ──────────────────
    JuridictionModel(
      id: 'jur-041',
      nom: 'Cour de Cassation – Chambre Pénale',
      adresse: 'Avenue de la Nation, Secteur 1, Baskuy',
      ville: 'Ouagadougou',
      ordre: OrdreJuridictionnel.penal,
      degree: DegreeJuridiction.troisiemeDegre,
      telephone: '+226 25 33 24 22',
      email: 'chambre.penale.cassation@justice.gov.bf',
    ),

    // ════════════════════════════════════════════════════════════════════════
    // ORDRE CONSTITUTIONNEL
    // ════════════════════════════════════════════════════════════════════════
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
