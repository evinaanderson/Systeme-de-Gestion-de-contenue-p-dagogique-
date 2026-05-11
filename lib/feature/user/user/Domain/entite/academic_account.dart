import 'package:sgcp/feature/user/user/Domain/entite/academic_path.dart';

class AcademicAccount {
  final AcademicPath academicPath;
  bool isActive;

  AcademicAccount({
    required this.academicPath,
    this.isActive = false,
  });

  Map<String, dynamic> toJson() {
    return {
      "academicPath": academicPath.toJson(),
      "isActive": isActive,
    };
  }

  factory AcademicAccount.fromJson(Map<String, dynamic> json) {
    return AcademicAccount(
      academicPath: AcademicPath.fromJson(json['academicPath']),
      isActive: json['isActive'] ?? false,
    );
  }
}