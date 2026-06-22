import 'juridiction_model.dart';

enum RequeteStatut {
  enAttente,
  enCours,
  approuvee,
  rejetee,
  audienceProgrammee,
  cloturee,
}

enum CompetenceType { territoriale, materielle, temporelle, personnelle }

extension RequeteStatutExtension on RequeteStatut {
  String get label {
    switch (this) {
      case RequeteStatut.enAttente:
        return 'En attente';
      case RequeteStatut.enCours:
        return 'En cours';
      case RequeteStatut.approuvee:
        return 'Approuvée';
      case RequeteStatut.rejetee:
        return 'Rejetée';
      case RequeteStatut.audienceProgrammee:
        return 'Audience programmée';
      case RequeteStatut.cloturee:
        return 'Clôturée';
    }
  }
}

class RequeteModel {
  final String id;
  final String avocatId;
  final String avocatNom;
  final String avocatMatricule;
  final String avocatEmail;
  final String titre;
  final String description;
  final List<String> documentsPaths; // Chemins locaux des documents
  final List<String> documentsNoms;
  final List<String> documentsUrls; // URLs Firebase Storage après upload
  final String juridictionId;
  final String juridictionNom;
  final OrdreJuridictionnel ordre;
  final DegreeJuridiction degree;
  final List<CompetenceType> competences;
  final String procedureApplicable;
  final RequeteStatut statut;
  final DateTime dateDepot;
  final DateTime? dateAudience;
  final String? salleAudience;
  final String? motifRejet;
  final String? observations;
  final String numeroReference;

  const RequeteModel({
    required this.id,
    required this.avocatId,
    required this.avocatNom,
    required this.avocatMatricule,
    required this.avocatEmail,
    required this.titre,
    required this.description,
    this.documentsPaths = const [],
    this.documentsNoms = const [],
    this.documentsUrls = const [],
    required this.juridictionId,
    required this.juridictionNom,
    required this.ordre,
    required this.degree,
    required this.competences,
    required this.procedureApplicable,
    this.statut = RequeteStatut.enAttente,
    required this.dateDepot,
    this.dateAudience,
    this.salleAudience,
    this.motifRejet,
    this.observations,
    required this.numeroReference,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'avocatId': avocatId,
      'avocatNom': avocatNom,
      'avocatMatricule': avocatMatricule,
      'avocatEmail': avocatEmail,
      'titre': titre,
      'description': description,
      'documentsPaths': documentsPaths,
      'documentsNoms': documentsNoms,
      'documentsUrls': documentsUrls,
      'juridictionId': juridictionId,
      'juridictionNom': juridictionNom,
      'ordre': ordre.index,
      'degree': degree.index,
      'competences': competences.map((c) => c.index).toList(),
      'procedureApplicable': procedureApplicable,
      'statut': statut.index,
      'dateDepot': dateDepot.toIso8601String(),
      'dateAudience': dateAudience?.toIso8601String(),
      'salleAudience': salleAudience,
      'motifRejet': motifRejet,
      'observations': observations,
      'numeroReference': numeroReference,
    };
  }

  factory RequeteModel.fromMap(Map<String, dynamic> map) {
    return RequeteModel(
      id: map['id'],
      avocatId: map['avocatId'],
      avocatNom: map['avocatNom'],
      avocatMatricule: map['avocatMatricule'],
      avocatEmail: map['avocatEmail'],
      titre: map['titre'],
      description: map['description'],
      documentsPaths: map['documentsPaths'] != null
          ? List<String>.from(map['documentsPaths'])
          : (map['documentPath'] != null ? [map['documentPath'] as String] : []),
      documentsNoms: map['documentsNoms'] != null
          ? List<String>.from(map['documentsNoms'])
          : (map['documentNom'] != null ? [map['documentNom'] as String] : []),
      documentsUrls: map['documentsUrls'] != null
          ? List<String>.from(map['documentsUrls'])
          : (map['documentUrl'] != null ? [map['documentUrl'] as String] : []),
      juridictionId: map['juridictionId'],
      juridictionNom: map['juridictionNom'],
      ordre: OrdreJuridictionnel.values[map['ordre']],
      degree: DegreeJuridiction.values[map['degree']],
      competences: (map['competences'] as List)
          .map((i) => CompetenceType.values[i])
          .toList(),
      procedureApplicable: map['procedureApplicable'],
      statut: RequeteStatut.values[map['statut']],
      dateDepot: DateTime.parse(map['dateDepot']),
      dateAudience: map['dateAudience'] != null
          ? DateTime.parse(map['dateAudience'])
          : null,
      salleAudience: map['salleAudience'],
      motifRejet: map['motifRejet'],
      observations: map['observations'],
      numeroReference: map['numeroReference'],
    );
  }

  RequeteModel copyWith({
    String? id,
    String? avocatId,
    String? avocatNom,
    String? avocatMatricule,
    String? avocatEmail,
    String? titre,
    String? description,
    List<String>? documentsPaths,
    List<String>? documentsNoms,
    List<String>? documentsUrls,
    String? juridictionId,
    String? juridictionNom,
    OrdreJuridictionnel? ordre,
    DegreeJuridiction? degree,
    List<CompetenceType>? competences,
    String? procedureApplicable,
    RequeteStatut? statut,
    DateTime? dateDepot,
    DateTime? dateAudience,
    String? salleAudience,
    String? motifRejet,
    String? observations,
    String? numeroReference,
  }) {
    return RequeteModel(
      id: id ?? this.id,
      avocatId: avocatId ?? this.avocatId,
      avocatNom: avocatNom ?? this.avocatNom,
      avocatMatricule: avocatMatricule ?? this.avocatMatricule,
      avocatEmail: avocatEmail ?? this.avocatEmail,
      titre: titre ?? this.titre,
      description: description ?? this.description,
      documentsPaths: documentsPaths ?? this.documentsPaths,
      documentsNoms: documentsNoms ?? this.documentsNoms,
      documentsUrls: documentsUrls ?? this.documentsUrls,
      juridictionId: juridictionId ?? this.juridictionId,
      juridictionNom: juridictionNom ?? this.juridictionNom,
      ordre: ordre ?? this.ordre,
      degree: degree ?? this.degree,
      competences: competences ?? this.competences,
      procedureApplicable: procedureApplicable ?? this.procedureApplicable,
      statut: statut ?? this.statut,
      dateDepot: dateDepot ?? this.dateDepot,
      dateAudience: dateAudience ?? this.dateAudience,
      salleAudience: salleAudience ?? this.salleAudience,
      motifRejet: motifRejet ?? this.motifRejet,
      observations: observations ?? this.observations,
      numeroReference: numeroReference ?? this.numeroReference,
    );
  }
}
