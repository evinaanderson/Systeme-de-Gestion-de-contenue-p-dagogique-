import 'package:flutter/material.dart';
import 'package:sgcp/feature/user/Etudiant/Home/ue/Application/usecase/usecase_ue.dart';
import 'package:sgcp/feature/user/Etudiant/Home/ue/Domain/entite/ue_entite.dart';
import 'package:sgcp/feature/user/Etudiant/Home/ue/injection_dependence_ue.dart';
import 'package:sgcp/feature/user/Etudiant/Home/ue/Presentation/Pages/form_update_page.dart';

class NavigationUser {
  final UsecaseUe usecaseUe;

  NavigationUser({required this.usecaseUe});

  Widget goToUpdateUePage(UeEntite ue) {
    return FormUpdatePage(
      ue: ue,
      onPresse: (UeEntite ue,BuildContext context) => usecaseUe.updateUe(ue, context),
    );
  }
}

class InjectionNavigationUe {
  static late NavigationUser navigationUser;

  static void init() {
    InjectionUsecaseUe.init();
    navigationUser = NavigationUser(usecaseUe: InjectionUsecaseUe.usecaseUe);
  }
}

