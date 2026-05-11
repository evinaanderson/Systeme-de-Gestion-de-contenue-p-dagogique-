class AppState {
  final bool isRegistered;
  final bool academicConfigured;
  final bool documentsSynced;

  AppState({
    required this.isRegistered,
    required this.academicConfigured,
    required this.documentsSynced,
  });

  Map<String, dynamic> toJson() => {
    "isRegistered": isRegistered,
    "academicConfigured": academicConfigured,
    "documentsSynced": documentsSynced,
  };

  factory AppState.fromJson(Map<String, dynamic> json) {
    return AppState(
      isRegistered: json["isRegistered"] ?? false,
      academicConfigured: json["academicConfigured"] ?? false,
      documentsSynced: json["documentsSynced"] ?? false,
    );
  }
}