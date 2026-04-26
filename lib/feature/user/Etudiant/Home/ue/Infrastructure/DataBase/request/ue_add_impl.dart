
import 'package:sgcp/feature/user/Etudiant/Home/ue/Domain/repositories/ue_repositories.dart';

class UeAddImpl implements UeAddRepositories {
  @override
  Future<bool> add(List<String> chamts) async {
    return await true;
  }
// tu dois implementer ces methodes au plus tard lundi
  @override
  bool controleChamts(List<String> chamts) {
    return true;
  }
}
