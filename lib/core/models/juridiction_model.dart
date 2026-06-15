enum OrdreJuridictionnel { civil, administratif, commercial, penal, constitutionnel }

enum DegreeJuridiction { premierDegre, secondDegre, troisiemeDegre }

extension OrdreJuridictionnelExtension on OrdreJuridictionnel {
  String get label {
    switch (this) {
      case OrdreJuridictionnel.civil:
        return 'Ordre Civil';
      case OrdreJuridictionnel.administratif:
        return 'Ordre Administratif';
      case OrdreJuridictionnel.commercial:
        return 'Ordre Commercial';
      case OrdreJuridictionnel.penal:
        return 'Ordre Pénal';
      case OrdreJuridictionnel.constitutionnel:
        return 'Ordre Constitutionnel';
    }
  }

  String get shortLabel {
    switch (this) {
      case OrdreJuridictionnel.civil:
        return 'Civil';
      case OrdreJuridictionnel.administratif:
        return 'Administratif';
      case OrdreJuridictionnel.commercial:
        return 'Commercial';
      case OrdreJuridictionnel.penal:
        return 'Pénal';
      case OrdreJuridictionnel.constitutionnel:
        return 'Constitutionnel';
    }
  }
}

extension DegreeJuridictionExtension on DegreeJuridiction {
  String get label {
    switch (this) {
      case DegreeJuridiction.premierDegre:
        return '1er Degré';
      case DegreeJuridiction.secondDegre:
        return '2ème Degré';
      case DegreeJuridiction.troisiemeDegre:
        return '3ème Degré';
    }
  }
}

class JuridictionModel {
  final String id;
  final String nom;
  final String adresse;
  final String ville;
  final OrdreJuridictionnel ordre;
  final DegreeJuridiction degree;
  final String telephone;
  final String email;
  final bool isActive;

  const JuridictionModel({
    required this.id,
    required this.nom,
    required this.adresse,
    required this.ville,
    required this.ordre,
    required this.degree,
    required this.telephone,
    required this.email,
    this.isActive = true,
  });

  String get nomComplet => '$nom - ${degree.label}';

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom': nom,
      'adresse': adresse,
      'ville': ville,
      'ordre': ordre.index,
      'degree': degree.index,
      'telephone': telephone,
      'email': email,
      'isActive': isActive,
    };
  }

  factory JuridictionModel.fromMap(Map<String, dynamic> map) {
    return JuridictionModel(
      id: map['id'],
      nom: map['nom'],
      adresse: map['adresse'],
      ville: map['ville'],
      ordre: OrdreJuridictionnel.values[map['ordre']],
      degree: DegreeJuridiction.values[map['degree']],
      telephone: map['telephone'],
      email: map['email'],
      isActive: map['isActive'] ?? true,
    );
  }
}
