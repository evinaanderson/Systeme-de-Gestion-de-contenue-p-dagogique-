// ============================================================
// ue_entite.dart — fix cast SQLite
// SQLite retourne parfois les entiers comme String selon la façon
// dont ils ont été insérés. fromMap() doit gérer les deux cas.
// ============================================================

class UeEntite {
  final int     id;
  final String  codeUe;
  final String  nomUe;
  final String  description;
  final String  semestre;
  final String  folderPath;
  final String  folderPathOnline;
  final String? localImagePath;
  final String  onlineImagePath;
  final String  idModule;
  final String  moduleLibelle;
  final int     moduleCredit;
  final DateTime? lastUpdatedAt;

  const UeEntite({
    required this.id,
    required this.codeUe,
    required this.nomUe,
    required this.description,
    this.semestre         = 'Semestre 1',
    required this.folderPath,
    this.folderPathOnline = '',
    this.localImagePath,
    this.onlineImagePath  = '',
    this.idModule         = 'mod_fond',
    this.moduleLibelle    = '',
    this.moduleCredit     = 0,
    this.lastUpdatedAt,
  });

  // ── Getters compatibilité ─────────────────────────────────
  String   getCodeUe()      => codeUe;
  String   getNomUe()       => nomUe;
  String   getDescription() => description;
  int      getId()          => id;
  String   getFolderPath()  => folderPath;
  String   getSemestre()    => semestre;
  bool     get hasLocalImage =>
      localImagePath != null && localImagePath!.isNotEmpty &&
      !localImagePath!.startsWith('assets/');

  String getImage() {
    if (hasLocalImage) return localImagePath!;
    return 'assets/images/default/Etudiant/defaultUe/Ue.jpeg';
  }

  // ============================================================
  // fromMap — robuste : accepte int OU String pour les champs numériques
  // ============================================================
  factory UeEntite.fromMap(Map<String, dynamic> map) {
    return UeEntite(
      id:               _parseInt(map['id']),
      codeUe:           _str(map['code_ue']),
      nomUe:            _str(map['nom_ue']),
      description:      _str(map['description']),
      semestre:         _str(map['semestre'], fallback: 'Semestre 1'),
      folderPath:       _str(map['folder_path']),
      folderPathOnline: _str(map['folder_path_online']),
      localImagePath:   map['local_image_path'] as String?,
      onlineImagePath:  _str(map['online_image_path']),
      idModule:         _str(map['id_module']),
      moduleLibelle:    _str(map['module_libelle']),
      moduleCredit:     _parseInt(map['module_credit']),
      lastUpdatedAt:    map['last_updated_at'] != null
          ? DateTime.tryParse(map['last_updated_at'] as String)
          : null,
    );
  }

  // ── Helpers de parsing sûrs ───────────────────────────────

  /// Convertit n'importe quelle valeur SQLite en int (0 si null/invalide).
  static int _parseInt(dynamic v) {
    if (v == null)           return 0;
    if (v is int)            return v;
    if (v is double)         return v.toInt();
    if (v is String) {
      return int.tryParse(v) ?? 0;
    }
    return 0;
  }

  /// Convertit en String non-null.
  static String _str(dynamic v, {String fallback = ''}) {
    if (v == null)   return fallback;
    if (v is String) return v;
    return v.toString();
  }

  // ── copyWith ──────────────────────────────────────────────
  UeEntite copyWith({
    int?      id,
    String?   codeUe,
    String?   nomUe,
    String?   description,
    String?   semestre,
    String?   folderPath,
    String?   folderPathOnline,
    String?   localImagePath,
    String?   onlineImagePath,
    String?   idModule,
    String?   moduleLibelle,
    int?      moduleCredit,
    DateTime? lastUpdatedAt,
  }) => UeEntite(
    id:               id               ?? this.id,
    codeUe:           codeUe           ?? this.codeUe,
    nomUe:            nomUe            ?? this.nomUe,
    description:      description      ?? this.description,
    semestre:         semestre         ?? this.semestre,
    folderPath:       folderPath       ?? this.folderPath,
    folderPathOnline: folderPathOnline  ?? this.folderPathOnline,
    localImagePath:   localImagePath   ?? this.localImagePath,
    onlineImagePath:  onlineImagePath  ?? this.onlineImagePath,
    idModule:         idModule         ?? this.idModule,
    moduleLibelle:    moduleLibelle    ?? this.moduleLibelle,
    moduleCredit:     moduleCredit     ?? this.moduleCredit,
    lastUpdatedAt:    lastUpdatedAt    ?? this.lastUpdatedAt,
  );
}