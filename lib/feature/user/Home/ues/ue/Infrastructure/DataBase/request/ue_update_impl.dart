
import 'package:sgcp/feature/user/Home/ues/ue/Domain/entite/ue_entite.dart';
import 'package:sgcp/feature/user/Home/ues/ue/Domain/repositories/ue_repositories.dart';

class UeUpdateImpl implements UeUpdateRepositories {
  @override
  Future<bool> update(UeEntite ue) async {
    return true;
  }
}
