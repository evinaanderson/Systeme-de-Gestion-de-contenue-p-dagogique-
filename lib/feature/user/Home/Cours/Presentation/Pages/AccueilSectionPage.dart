import 'package:flutter/material.dart';
import 'package:sgcp/feature/user/Core/Domaine/Entite/floating_boutons_Item_entiter.dart';
import 'package:sgcp/feature/user/Core/Presentation/Widgets/Appbar/AppBar.dart';
import 'package:sgcp/feature/user/Core/Presentation/Widgets/Boutons/my_floationg_buttons_ue.dart';
import 'package:sgcp/feature/user/Core/Presentation/Widgets/Drawer/drawer.dart';
import 'package:sgcp/feature/user/Home/Cours/Application/usecase_cours.dart';
import 'package:sgcp/feature/user/Home/Cours/Presentation/Pages/formsAddCours.dart';
import 'package:sgcp/feature/user/Home/Cours/Presentation/Pages/formsAddSectionPage.dart';
import 'package:sgcp/feature/user/Home/Cours/Presentation/Widgets/sectionWidget.dart';
import 'package:sgcp/feature/user/Home/Examens/Application/usecase/usecase_Examen.dart';
import 'package:sgcp/feature/user/Home/Examens/Presentation/widgets/examens_widget.dart';
import 'package:sgcp/feature/user/Home/ue/Domain/entite/ue_entite.dart';
import 'package:sgcp/feature/user/user/Application/usecase_user.dart';
import 'package:sgcp/feature/user/Integration/core/injection_dependences.dart';

class SectionPage extends StatefulWidget {
  int selectedIndex;
  final UeEntite ue;
  final UsecaseCours usecaseCours;
  final UsecaseExamens usecaseExamens;
  final UsecaseUser usecaseUser;

  SectionPage({
    super.key,
    this.selectedIndex = 0,
    required this.ue,
    required this.usecaseCours,
    required this.usecaseExamens,
    required this.usecaseUser,
  });

  @override
  State<SectionPage> createState() => _SectionPageState();
}

class _SectionPageState extends State<SectionPage> {
  bool isOpen = false;
  int selectedIndex = 0;

  late final List<FloatingBoutonsItemEntiter> items = [
    FloatingBoutonsItemEntiter(
      icon: Icons.menu_book,
      label: "Cours et Exercices",
      onPressed: (context) {
        Navigator.push(context,
            MaterialPageRoute(builder: (_) => formsAddCourPage()));
      },
    ),
    FloatingBoutonsItemEntiter(
      icon: Icons.description,
      label: "Examens",
      onPressed: (context) {
        Navigator.push(context,
            MaterialPageRoute(builder: (_) => formsAddSectionPage()));
      },
    ),
    FloatingBoutonsItemEntiter(
      icon: Icons.bookmark_outline_sharp,
      label: "Rapport de Stage",
      onPressed: (context) {
        Navigator.push(context,
            MaterialPageRoute(builder: (_) => formsAddSectionPage()));
      },
    ),
  ];

  final List<String> labels = [
    'cours et exercices',
    'Travaux pratique',
    'Controle continue',
    'Sessions normale',
    'Sessions Rattrapage',
    'Rapport de Stage',
  ];

  final List<IconData> icons = [
    Icons.menu_book,
    Icons.handyman,
    Icons.folder_open,
    Icons.wallet,
    Icons.archive,
    Icons.bookmark_outline_sharp,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: MyDrawer.hamburger(context),
      // FutureBuilder(
      //   future: Future.wait([
      //     widget.usecaseUser.getInfosProfile(),
      //     widget.usecaseUser.getInfosCompte(),
      //     widget.usecaseUser.getAllCompte(),
      //   ]),
      //   builder: (context, snapshot) {
      //     if (!snapshot.hasData) {
      //       return const Drawer(
      //         child: Center(child: CircularProgressIndicator()),
      //       );
      //     }
      //     final data = snapshot.data as List;
      //     return MyDrawer.hamburger(context, data[0], data[1], data[2]);
      //   },
      // ),

      // IMPORTANT : SUPPRESSION PADDING GLOBAL
      body: CustomScrollView(
  slivers: [

    // ================= APPBAR UNIQUE =================
    SliverAppBar(
      pinned: true,
      floating: false,
      elevation: 0,
      expandedHeight: 220,
      automaticallyImplyLeading: false,

      // HEADER QUAND COLLAPSE
      title: Text(
        "${widget.ue.getCodeUe()} : ${widget.ue.getNomUe()}",
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),

      centerTitle: true,

      // ================= HEADER EXPANDED =================
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              const SizedBox(height: 50),

              // IMAGE + TEXT CENTRÉS
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [

                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(
                      widget.ue.getImage(),
                      width: 60,   // plus grand
                      height: 60,
                      fit: BoxFit.cover,
                    ),
                  ),

                  const SizedBox(width: 12),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.ue.getCodeUe(),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        widget.ue.getNomUe(),
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // DESCRIPTION CENTRÉE
              Text(
                widget.ue.getDescription(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),

      // ================= TABS =================
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: Container(
          color: Colors.white,
          height: 60,
          child: MyAppBar(
            selectedIndex: selectedIndex,
            onTabChanged: (i) => setState(() => selectedIndex = i),
            labels: labels,
            icons: icons,
          ),
        ),
      ),
    ),

    // ================= BODY =================
    SliverToBoxAdapter(
      child: FutureBuilder(
        key: ValueKey(selectedIndex),
        future: getBodyWidget(selectedIndex),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return snapshot.data!;
        },
      ),
    ),
  ],
),

      floatingActionButton: MyFloatingButtonsUe(
        isOpen: isOpen,
        items: items,
        onMainPressed: () {
          setState(() => isOpen = !isOpen);
        },
      ),
    );
  }

  Future<Widget> getBodyWidget(int index) async {
    switch (index) {
      case 0:
        return Column(
          children: (await widget.usecaseCours.getAllCours(widget.ue))
              .map((c) => SectionWidget(
                    section: c,
                    usecaseCours: widget.usecaseCours,
                    onTap: () async {
                      AppInjection.init();
                      Navigator.push(
                        context, 
                        PageRouteBuilder(
                          pageBuilder: (_, __, ___) => AppInjection.navigationFlow.goFileCours(c),
                        )
                      );
                    },
                  ))
              .toList(),
        );

      case 1:
        return Column(
          children: (await widget.usecaseExamens.getAllExamensTP())
              .map((e) => ExamensWidget(
                    examen: e,
                    usecaseExamen: widget.usecaseExamens,
                    onTap: () async {
                      AppInjection.init();
                      Navigator.push(
                        context, 
                        PageRouteBuilder(
                          pageBuilder: (_, __, ___) => AppInjection.navigationFlow.goFileExamens(e),
                        )
                      );
                    },
                  ))
              .toList(),
        );

      case 2:
        return Column(
          children: (await widget.usecaseExamens.getAllExamensCC())
              .map((e) => ExamensWidget(
                    examen: e,
                    usecaseExamen: widget.usecaseExamens,
                    onTap: () async {
                      AppInjection.init();
                      Navigator.push(
                        context, 
                        PageRouteBuilder(
                          pageBuilder: (_, __, ___) => AppInjection.navigationFlow.goFileExamens(e),
                        )
                      );
                    },
                  ))
              .toList(),
        );

      case 3:
        return Column(
          children: (await widget.usecaseExamens.getAllExamensSN())
              .map((e) => ExamensWidget(
                    examen: e,
                    usecaseExamen: widget.usecaseExamens,
                    onTap: () async {
                      AppInjection.init();
                      Navigator.push(
                        context, 
                        PageRouteBuilder(
                          pageBuilder: (_, __, ___) => AppInjection.navigationFlow.goFileExamens(e),
                        )
                      );
                    },
                  ))
              .toList(),
        );

      case 4:
        return Column(
          children: (await widget.usecaseExamens.getAllExamensSR())
              .map((e) => ExamensWidget(
                    examen: e,
                    usecaseExamen: widget.usecaseExamens,
                    onTap: () async {
                      AppInjection.init();
                      Navigator.push(
                        context, 
                        PageRouteBuilder(
                          pageBuilder: (_, __, ___) => AppInjection.navigationFlow.goFileExamens(e),
                        )
                      );
                    },
                  ))
              .toList(),
        );

      case 5:
        return Column(
          children: (await widget.usecaseExamens.getAllExamensR())
              .map((e) => ExamensWidget(
                    examen: e,
                    usecaseExamen: widget.usecaseExamens,
                    onTap: () async {
                      AppInjection.init();
                      Navigator.push(
                        context, 
                        PageRouteBuilder(
                          pageBuilder: (_, __, ___) => AppInjection.navigationFlow.goFileExamens(e),
                        )
                      );
                    },
                  ))
              .toList(),
        );

      default:
        return const Center(child: Text("Aucune donnée"));
    }
  }
}