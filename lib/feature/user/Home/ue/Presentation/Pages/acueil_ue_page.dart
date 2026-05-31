// ============================================================
// acueil_ue_page.dart — SGCP v3
// Correction : case 1 (Semestre 2) appelle getAllUeSemestre2()
// ============================================================

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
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
import 'package:sgcp/feature/user/user/Application/usecase_user.dart';

class AcueilUePage extends StatefulWidget {
  int selectedIndex;
  final UsecaseExamens usercaseExamens;
  final UsecaseCours   usecaseCours;
  final UsecaseUser    usecaseUser;
  final UsecaseDataFile usecaseFile;
  final UsecaseUe      usecaseUe;
  final UsecaseGroupe  usecaseGroupe;
  final List<FloatingBoutonsItemEntiter> items;

  AcueilUePage({
    super.key,
    this.selectedIndex = 0,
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
      drawer: MyDrawer(),
      appBar: MyAppBar(
        selectedIndex: widget.selectedIndex,
        onTabChanged: (i) => setState(() => widget.selectedIndex = i),
        labels: widget.items.map((item) => item.label).toList(),
        icons: widget.items.map((item) => item.icon).toList(),
      ),
      body: FutureBuilder<Widget>(
        future: getBodyWidget(widget.selectedIndex),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text(
                "Erreur : ${snapshot.error}",
                style: const TextStyle(color: Colors.red),
              ),
            );
          }
          return snapshot.data ?? const SizedBox.shrink();
        },
      ),
      floatingActionButton: widget.selectedIndex == 2
          ? MyFloatingButtonsUe(
              isOpen: isOpen,
              items: [widget.items[2]],
              onMainPressed: () => setState(() => isOpen = !isOpen),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Future<Widget> getBodyWidget(int index) async {
    switch (index) {

      // ── Semestre 1 ──────────────────────────────────────
      case 0:
        return BodyWidget.listWidget<UeEntite>(
          items: await widget.usecaseUe.getAllUeSemestre1(),
          emptyWidget: _emptyLottie(
            "assets/images/lotties/Cloud robotics abstract.json",
            "Aucune UE disponible pour le Semestre 1",
          ),
          builder: (context, ue) => UeWidget(
            ue: ue,
            usecaseUe: widget.usecaseUe,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SectionPage(
                  ue: ue,
                  usecaseCours:   widget.usecaseCours,
                  usecaseExamens: widget.usercaseExamens,
                  usecaseUser:    widget.usecaseUser,
                ),
              ),
            ),
          ),
        );

      // ── Semestre 2 ──────────────────────────────────────
      case 1:
        return BodyWidget.listWidget<UeEntite>(
          // CORRECTION : était getAllUeSemestre1()
          items: await widget.usecaseUe.getAllUeSemestre2(),
          emptyWidget: _emptyLottie(
            "assets/images/lotties/Cloud robotics abstract.json",
            "Aucune UE disponible pour le Semestre 2",
          ),
          builder: (context, ue) => UeWidget(
            ue: ue,
            usecaseUe: widget.usecaseUe,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SectionPage(
                  ue: ue,
                  usecaseCours:   widget.usecaseCours,
                  usecaseExamens: widget.usercaseExamens,
                  usecaseUser:    widget.usecaseUser,
                ),
              ),
            ),
          ),
        );

      // ── Groupes ─────────────────────────────────────────
      case 2:
        return BodyWidget.listWidget<GroupesEntiter>(
          items: await widget.usecaseGroupe.getAllGroupe(),
          emptyWidget: _emptyLottie(
            "assets/images/lotties/Cloud robotics abstract.json",
            "Aucun groupe disponible",
          ),
          builder: (context, groupe) => GroupeWidget(
            groupe: groupe,
            usecaseGroupe: widget.usecaseGroupe,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SousGroupePage(
                  groupeEntiter: groupe,
                  usecaseGroupe:  widget.usecaseGroupe,
                  // usecaseUser:    widget.usecaseUser, 
                  // groupeEntiter: null,
                ),
              ),
            ),
          ),
        );

      // ── Récents ─────────────────────────────────────────
      case 3:
        try {
          return BodyWidget.listWidget<FileEntite>(
            items: await widget.usecaseFile.getAllRecent(),
            emptyWidget: _emptyLottie(
              "assets/images/lotties/Cloud robotics abstract.json",
              "Aucun fichier récent",
            ),
            builder: (context, file) => FileWidget(
              file: file,
              usecaseDataFile: widget.usecaseFile,
              onTap: () {},
            ),
          );
        } catch (e) {
          return Center(child: Text("Erreur Récents : $e"));
        }

      // ── Favoris ─────────────────────────────────────────
      case 4:
        try {
          return BodyWidget.listWidget<FileEntite>(
            items: await widget.usecaseFile.getAllFavorite(),
            emptyWidget: _emptyLottie(
              "assets/images/lotties/Cloud robotics abstract.json",
              "Aucun fichier favori",
            ),
            builder: (context, file) => FileWidget(
              file: file,
              usecaseDataFile: widget.usecaseFile,
              onTap: () {},
            ),
          );
        } catch (e) {
          return Center(child: Text("Erreur Favoris : $e"));
        }

      default:
        return const Center(child: Text("Mes cours et Exercices"));
    }
  }

  Widget _emptyLottie(String asset, String message) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Lottie.asset(asset, height: 180),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
