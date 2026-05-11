class AcademicPath{
  final String universiteId;
  final String universiteNom;

  final String faculteId;
  final String faculteNom;

  final String filiereId;
  final String filiereNom;

  final String niveauId;
  final String niveauNom;

  const AcademicPath({
    required this.universiteId,
    required this.universiteNom,
    required this.faculteId,
    required this.faculteNom,
    required this.filiereId,
    required this.filiereNom,
    required this.niveauId,
    required this.niveauNom,
  });

  String get repertoire {
    return "${_sanitize(universiteNom)}/"
        "${_sanitize(faculteNom)}/"
        "${_sanitize(filiereNom)}/"
        "${_sanitize(niveauNom)}/";
  }

  static String _sanitize(String value) {
    return value
        .trim()
        .replaceAll(" ", "_")
        .replaceAll("'", "")
        .replaceAll("-", "_");
  }

  Map<String, dynamic> toJson() {
    return {
      "universiteId": universiteId,
      "universiteNom": universiteNom,
      "faculteId": faculteId,
      "faculteNom": faculteNom,
      "filiereId": filiereId,
      "filiereNom": filiereNom,
      "niveauId": niveauId,
      "niveauNom": niveauNom,
      "repertoire": repertoire,
    };
  }

  factory AcademicPath.fromJson(Map<String, dynamic> json) {
    return AcademicPath(
      universiteId: json['universiteId'],
      universiteNom: json['universiteNom'],
      faculteId: json['faculteId'],
      faculteNom: json['faculteNom'],
      filiereId: json['filiereId'],
      filiereNom: json['filiereNom'],
      niveauId: json['niveauId'],
      niveauNom: json['niveauNom'],
    );
  }
}