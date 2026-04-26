
import 'package:sgcp/feature/user/Etudiant/Home/ue/Domain/entite/ue_entite.dart';
import 'package:sgcp/feature/user/Etudiant/Home/ue/Domain/repositories/ue_repositories.dart';

class UeUpdateImpl implements UeUpdateRepositories{
  @override
  Future<bool> update(UeEntite ue) async {
    return true;
  }
}
