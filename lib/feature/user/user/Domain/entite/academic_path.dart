class AcademicPath {
  final String universiteId;
  final String universiteNom;
  final String universiteCode;
  final String faculteId;
  final String faculteNom;
  final String faculteCode;
  final String departementId;
  final String departementNom;
  final String departementCode;
  final String filiereId;
  final String filiereNom;
  final String filiereCode;
  final String cycleId;
  final String cycleNom;
  final String cycleCode;
  final String niveauId;
  final String niveauNom;
  final String niveauCode;
  final String matricule;

  const AcademicPath({
    required this.universiteId,
    required this.universiteNom,
    required this.faculteId,
    required this.faculteNom,
    required this.departementId,
    required this.departementNom,
    required this.filiereId,
    required this.filiereNom,
    required this.cycleId,
    required this.cycleNom,
    required this.niveauId,
    required this.niveauNom,
    required this.matricule, 
    required this.universiteCode, 
    required this.faculteCode, 
    required this.departementCode, 
    required this.filiereCode, 
    required this.cycleCode, 
    required this.niveauCode,
  });

  Map<String, dynamic> toJson() => {
    'universiteId': universiteId,
    'universiteNom': universiteNom,
    'universiteCode': universiteCode,
    'faculteId': faculteId,
    'faculteNom': faculteNom,
    'faculteCode':faculteCode,
    'departementId': departementId,
    'departementNom': departementNom,
    'departementCode': departementCode,
    'filiereId': filiereId,
    'filiereNom': filiereNom,
    'filiereCode': filiereCode,
    'cycleId': cycleId,
    'cycleNom': cycleNom,
    'cycleCode': cycleCode,
    'niveauId': niveauId,
    'niveauNom': niveauNom,
    'niveauCode': niveauCode,
    'matricule': matricule,
    'repertoire': repertoire,
  };

  factory AcademicPath.fromJson(Map<String, dynamic> json) => AcademicPath(
    universiteId: json['universiteId'] ?? '',
    universiteNom: json['universiteNom'] ?? '',
    universiteCode: json['universiteCode'] ?? '',
    faculteId: json['faculteId'] ?? '',
    faculteNom: json['faculteNom'] ?? '',
    faculteCode: json['faculteCode'] ?? '', 
    departementId: json['departementId'] ?? '',
    departementNom: json['departementNom'] ?? '',
    departementCode: json['departementCode'] ?? '', 
    filiereId: json['filiereId'] ?? '',
    filiereNom: json['filiereNom'] ?? '',
    filiereCode: json['filiereCode'] ?? '',
    cycleId: json['cycleId'] ?? '',
    cycleNom: json['cycleNom'] ?? '',
    cycleCode: json['cycleCode'] ?? '',
    niveauId: json['niveauId'] ?? '',
    niveauNom: json['niveauNom'] ?? '',
    niveauCode: json['niveauCode'] ?? '',
    matricule: json['matricule'] ?? '',
  );

  String get repertoire => "${_s(universiteCode)}/${_s(faculteCode)}/${_s(departementCode)}/${_s(filiereCode)}/${_s(cycleCode)}/${_s(niveauCode)}";

  static String _s(String v) => v.trim().replaceAll(' ', '_').replaceAll("'", '').replaceAll('-', '_');
}
