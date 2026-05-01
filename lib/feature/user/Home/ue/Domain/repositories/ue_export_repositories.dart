
import 'package:sgcp/feature/user/Home/ue/Domain/entite/ue_entite.dart';

abstract class UeExportRepositories {
  Future<bool> exportFile(UeEntite ue);
}
