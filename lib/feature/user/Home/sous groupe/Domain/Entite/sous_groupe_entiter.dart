// ============================================================
// sous_groupe_entiter.dart — SGCP v2
// Ajout : copyWith pour la mise à jour partielle
// ============================================================

class SousGroupeEntiter {
  final int    id;
  final int    idGroupe;
  final String libelle;
  final String image;
  final String description;
  final String folder;

  const SousGroupeEntiter({
    required this.id,
    required this.idGroupe,
    required this.libelle,
    required this.image,
    required this.description,
    required this.folder,
  });

  SousGroupeEntiter copyWith({
    int?    id,
    int?    idGroupe,
    String? libelle,
    String? image,
    String? description,
    String? folder,
  }) {
    return SousGroupeEntiter(
      id:          id          ?? this.id,
      idGroupe:    idGroupe    ?? this.idGroupe,
      libelle:     libelle     ?? this.libelle,
      image:       image       ?? this.image,
      description: description ?? this.description,
      folder:      folder      ?? this.folder,
    );
  }

  /// Construit depuis une ligne SQLite
  factory SousGroupeEntiter.fromMap(Map<String, dynamic> row) {
    return SousGroupeEntiter(
      id:          row['id']          as int,
      idGroupe:    row['id_groupe']   as int,
      libelle:     row['libelle']     as String,
      image:       row['image']       as String? ??
                   'assets/images/default/Etudiant/DefaultGroupe/Groupe.jpeg',
      description: row['description'] as String? ?? '',
      folder:      row['folder']      as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
    'id':          id,
    'id_groupe':   idGroupe,
    'libelle':     libelle,
    'image':       image,
    'description': description,
    'folder':      folder,
  };
}
