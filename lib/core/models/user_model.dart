enum UserRole { avocat, greffier, admin }

class UserModel {
  final String id;
  final String nom;
  final String prenom;
  final String email;
  final String telephone;
  final String matricule; // Numéro matricule avocat ou greffier
  final UserRole role;
  final String? juridictionId; // Pour les greffiers
  final DateTime createdAt;

  const UserModel({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.email,
    required this.telephone,
    required this.matricule,
    required this.role,
    this.juridictionId,
    required this.createdAt,
  });

  String get fullName => '$prenom $nom';

  String get roleLabel {
    switch (role) {
      case UserRole.avocat:
        return 'Avocat';
      case UserRole.greffier:
        return 'Greffier';
      case UserRole.admin:
        return 'Administrateur';
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom': nom,
      'prenom': prenom,
      'email': email,
      'telephone': telephone,
      'matricule': matricule,
      'role': role.index,
      'juridictionId': juridictionId,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      nom: map['nom'],
      prenom: map['prenom'],
      email: map['email'],
      telephone: map['telephone'],
      matricule: map['matricule'],
      role: UserRole.values[map['role']],
      juridictionId: map['juridictionId'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  UserModel copyWith({
    String? id,
    String? nom,
    String? prenom,
    String? email,
    String? telephone,
    String? matricule,
    UserRole? role,
    String? juridictionId,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      prenom: prenom ?? this.prenom,
      email: email ?? this.email,
      telephone: telephone ?? this.telephone,
      matricule: matricule ?? this.matricule,
      role: role ?? this.role,
      juridictionId: juridictionId ?? this.juridictionId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
