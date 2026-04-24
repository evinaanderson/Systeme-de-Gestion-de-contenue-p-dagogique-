import 'package:flutter/material.dart';
import 'package:sgcp/feature/user/Home/ues/ue/Application/usecase/usecase_ue.dart';
import 'package:sgcp/feature/user/Home/ues/ue/Domain/entite/ue_entite.dart';
import 'package:sgcp/feature/user/Home/ues/ue/Presentation/Pages/form_update_page.dart';
import 'package:sgcp/feature/user/Home/ues/ue/injection_dependence_ue.dart';

class NavigationUser {
  final UsecaseUe usecaseUe;

  NavigationUser({required this.usecaseUe});

  Widget goToUpdateUePage(UeEntite ue) {
    return FormUpdatePage(
      ue: ue,
      onPresse: (ue, context) => usecaseUe.updateUe(ue, context),
    );
  }
  // =============================================================================================

  // Widget goToAddUePage() {
  //   return formsAddUePage(
  //     addUe: (List<String> chamts, context) => usecaseUe.addUe(chamts, context)
  //   );
  // }

  // =============================================================================================
}

class InjectionNavigationUe {
  static late NavigationUser navigationUser;

  static void init() {
    InjectionUsecaseUe.init();
    navigationUser = NavigationUser(usecaseUe: InjectionUsecaseUe.usecaseUe);
  }
}

