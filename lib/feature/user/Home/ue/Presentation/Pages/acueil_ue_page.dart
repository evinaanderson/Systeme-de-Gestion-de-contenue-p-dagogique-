import 'package:flutter/material.dart';
import 'package:sgcp/feature/user/Core/Domaine/Entite/floating_boutons_Item_entiter.dart';
import 'package:sgcp/feature/user/Core/Presentation/Widgets/Appbar/AppBar.dart';
import 'package:sgcp/feature/user/Core/Presentation/Widgets/Body/body_widget.dart';
import 'package:sgcp/feature/user/Core/Presentation/Widgets/Boutons/my_floationg_buttons_ue.dart';
import 'package:sgcp/feature/user/Core/Presentation/Widgets/Drawer/drawer.dart';
import 'package:sgcp/feature/user/Home/files/Application/usecase/usecase_data_file.dart';
import 'package:sgcp/feature/user/Home/files/Domain/Entite/file_entiter.dart';
import 'package:sgcp/feature/user/Home/files/Presentation/Widgets/files_widget.dart';
import 'package:sgcp/feature/user/Home/groupe/Application/usecase/usecase_groupe.dart';
import 'package:sgcp/feature/user/Home/groupe/Domain/Entite/groupes_entiter.dart';
import 'package:sgcp/feature/user/Home/groupe/Presentation/Widgets/groupe_widget.dart';
import 'package:sgcp/feature/user/Home/Cours/Application/usecase_cours.dart';
import 'package:sgcp/feature/user/Home/Cours/Presentation/Pages/AccueilSectionPage.dart';
import 'package:sgcp/feature/user/Home/Examens/Application/usecase/usecase_Examen.dart';
import 'package:sgcp/feature/user/Home/sous%20groupe/Presentation/pages/sous_groupe_page.dart';
import 'package:sgcp/feature/user/Home/ue/Application/usecase/usecase_ue.dart';
import 'package:sgcp/feature/user/Home/ue/Domain/entite/ue_entite.dart';
import 'package:sgcp/feature/user/Home/ue/Presentation/Widgets/ue_widget.dart';
// import 'package:sgcp/feature/user/Etudiant/Home/ues/ue/Presentation/Widgets/ue_widget.dart';
import 'package:sgcp/feature/user/user/Application/usecase_user.dart';

class AcueilUePage extends StatefulWidget {
  int selectedIndex;
  // final List<FileEntite> recents;
  // final List<GroupesEntiter> groupes;
  // final List<FileEntite> favories;
  final UsecaseExamens usercaseExamens;
  final UsecaseCours usecaseCours;
  final UsecaseUser usecaseUser;
  final UsecaseDataFile usecaseFile;
  final UsecaseUe usecaseUe;
  final UsecaseGroupe usecaseGroupe;
  final List<FloatingBoutonsItemEntiter> items;

  AcueilUePage({
    super.key,
    this.selectedIndex = 0,

    // required this.favories,
    // required this.groupes,
    // required this.recents,
    // required this.infosCompte,
    required this.usercaseExamens,
    required this.usecaseUser,
    required this.items,
    required this.usecaseFile,
    required this.usecaseGroupe,
    required this.usecaseUe,
    required this.usecaseCours,
  });

  @override
  State<AcueilUePage> createState() => _AcueilUePageState();
}

class _AcueilUePageState extends State<AcueilUePage> {
  bool isOpen = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: MyDrawer.hamburger(context),
      appBar: MyAppBar(
        selectedIndex: widget.selectedIndex,
        onTabChanged: (i) => setState(() => widget.selectedIndex = i),
        labels: widget.items.map((item) => item.label).toList(),
        icons: widget.items.map((item) => item.icon).toList(),
      ),
      body: FutureBuilder(
        future: getBodyWidget(widget.selectedIndex),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Erreur: ${snapshot.hasError}"));
          } else {
            return snapshot.data!;
          }
        },
      ),
      floatingActionButton: widget.selectedIndex == 2 ? MyFloatingButtonsUe(
        isOpen: isOpen,
        items: widget.items.sublist(0, 3),
        onMainPressed: () {
          setState(() => isOpen = !isOpen);
        },
      ): null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Future<Widget> getBodyWidget(int index) async {
    switch (index) {
      // =========================    Semestre 1    ============================

      case 0:
        return BodyWidget.listWidget<UeEntite>(
          items: await widget.usecaseUe.getAllUeSemestre1(),
          builder: (context, ue) {
            return UeWidget(
              ue: ue, 
              usecaseUe: widget.usecaseUe, 
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SectionPage(
                      ue: ue,
                    usecaseCours: widget.usecaseCours,
                    usecaseExamens: widget.usercaseExamens,
                    usecaseUser: widget.usecaseUser),
                  ),
                );
              }
            );
          }
        );
      // =========================    Semestre 2    ============================
      case 1:
        return BodyWidget.listWidget<UeEntite>(
          items: await widget.usecaseUe.getAllUeSemestre2(),
          builder: (context, ue) {
            return UeWidget(
              ue: ue,
              usecaseUe: widget.usecaseUe,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SectionPage(
                      ue: ue,
                    usecaseCours: widget.usecaseCours,
                    usecaseExamens: widget.usercaseExamens,
                    usecaseUser: widget.usecaseUser),
                  ),
                );
              }
            );
          },
        );
      // =======================    Groupe      ================================
      case 2:
        return BodyWidget.listWidget<GroupesEntiter>(
          items: await widget.usecaseGroupe.getAllGroupe(),
          builder: (context, groupe) {
            return GroupeWidget(
              groupe: groupe,
              usecaseGroupe: widget.usecaseGroupe,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SousGroupePage(
                      groupesEntiter: groupe,
                      usecaseGroupe:  widget.usecaseGroupe,
                      usecaseUser: widget.usecaseUser
                    ),
                  ),
                );
              },
            );
          },
        );
      // =======================   Recent   ====================================
      case 3:
        try {
          final files = await widget.usecaseFile.getAllRecent();
          print("les recents count: ${files.length}");
          return BodyWidget.listWidget<FileEntite>(
            items: await widget.usecaseFile.getAllRecent(),
            builder: (context, file) {
              return FileWidget(
                file: file,
                usecaseDataFile: widget.usecaseFile,
                onTap: () {},
              );
            },
          );
        } catch (e, stack) {
          print("Erreur Recent : $e");
          print(stack);
          return Center(child: Text("Erreur Recent : $e"));
        }
      // ========================   Favorie   ==================================
      case 4:
        try {
          final files = await widget.usecaseFile.getAllFavorite();
          print("les favorie count: ${files.length}");
          return BodyWidget.listWidget<FileEntite>(
            items: await widget.usecaseFile.getAllFavorite(),
            builder: (context, file) {
              return FileWidget(
                file: file,
                usecaseDataFile: widget.usecaseFile,
                onTap: () {},
              );
            },
          );
        } catch (e, stack) {
          print("Erreur Favorite : $e");
          print(stack);
          return Center(child: Text("Erreur Recent : $e"));
        }
      // ======================    Defaut   ====================================
      default:
        return const Center(child: Text('Mes cours et Exercices'));
    }
  }
}
























// import 'package:synergie_tech_doc/Features/User/Core/Presentation/Widgets/appbar/AppBar.dart';
// // import 'package:synergie_tech_doc/Features/User/Core/Presentation/Widgets/Animate.dart';
// import 'package:synergie_tech_doc/Features/User/Core/Presentation/Widgets/body.dart';
// import 'package:synergie_tech_doc/Features/User/Core/Presentation/Widgets/drawer/drawer.dart';

  // final List<String> labels = [
  //   'Semestre 1',
  //   'Semestre 2',
  //   'Groupes',
  //   'Recents',
  //   'Favories'

  // ];

  // final List<IconData> icons = [
  //   Icons.calendar_today,
  //   Icons.calendar_month,
  //   Icons.inventory,
  //   Icons.history,
  //   Icons.favorite
  // ];

  // final List<Ue> Ues = [
  //   Ue(
  //     codeUe: 'TIC 121',
  //     nomUe: 'Programmation Structurer',
  //     description: 'intitialisation dans le paragmine de la poo',
  //     image: 'assets/images/Poo.jpeg',
  //     id: 1,
  //     folderPath: 'TIC L2',
  //   ),
  //   Ue(
  //     codeUe: 'TIC 131',
  //     nomUe: 'Programmation Oriente Objet',
  //     description: 'intitialisation dans le paragmine de la poo',
  //     image: 'assets/images/alb.jpeg',
  //     id: 2,
  //     folderPath: 'TIC L2',
  //   ),
  //   Ue(
  //     codeUe: 'TIC 111',
  //     nomUe: 'Analyse',
  //     description: 'intitialisation dans le paragmine de la poo',
  //     image: 'assets/images/albert.jpeg',
  //     id: 3,
  //     folderPath: 'TIC L2',
  //   ),
  //   Ue(
  //     codeUe: 'TIC 121',
  //     nomUe: 'Algebre',
  //     description: 'intitialisation dans le paragmine de la poo',
  //     image: 'assets/images/tp.jpeg',
  //     id: 4,
  //     folderPath: 'TIC L2',
  //   ),
  // ];