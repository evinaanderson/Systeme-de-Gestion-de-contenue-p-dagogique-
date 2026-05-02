import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
// import 'package:sgcp/feature/user/Core/Domaine/Entite/floating_boutons_Item_entiter.dart';
import 'package:sgcp/feature/user/Core/Presentation/Widgets/Appbar/AppBar.dart';
// import 'package:sgcp/feature/user/Core/Presentation/Widgets/Boutons/my_floationg_buttons_ue.dart';
import 'package:sgcp/feature/user/Core/Presentation/Widgets/Drawer/drawer.dart';
import 'package:sgcp/feature/user/Home/Cours/Application/usecase_cours.dart';
import 'package:sgcp/feature/user/Home/Cours/Presentation/Widgets/anciens_cours.dart';
// import 'package:sgcp/feature/user/Home/Cours/Presentation/Pages/formsAddCours.dart';
// import 'package:sgcp/feature/user/Home/Cours/Presentation/Pages/formsAddSectionPage.dart';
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

  // late final List<FloatingBoutonsItemEntiter> items = [
  //   FloatingBoutonsItemEntiter(
  //     icon: Icons.menu_book,
  //     label: "Cours et Exercices",
  //     onPressed: (context) {
  //       Navigator.push(context,
  //           MaterialPageRoute(builder: (_) => formsAddCourPage()));
  //     },
  //   ),
  //   FloatingBoutonsItemEntiter(
  //     icon: Icons.description,
  //     label: "Examens",
  //     onPressed: (context) {
  //       Navigator.push(context,
  //           MaterialPageRoute(builder: (_) => formsAddSectionPage()));
  //     },
  //   ),
  //   FloatingBoutonsItemEntiter(
  //     icon: Icons.bookmark_outline_sharp,
  //     label: "Rapport de Stage",
  //     onPressed: (context) {
  //       Navigator.push(context,
  //           MaterialPageRoute(builder: (_) => formsAddSectionPage()));
  //     },
  //   ),
  // ];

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
          // color: Colors.white,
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
                          // color: Colors.white,
                        ),
                      ),
                      Text(
                        widget.ue.getNomUe(),
                        style: const TextStyle(
                          fontSize: 16,
                          // color: Colors.white,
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
                  // color: Colors.white70,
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
          // color: Colors.white,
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

      // floatingActionButton: MyFloatingButtonsUe(
      //   isOpen: isOpen,
      //   items: items,
      //   onMainPressed: () {
      //     setState(() => isOpen = !isOpen);
      //   },
      // ),
    );
  }

  
  // =========================
  // BODY PRINCIPAL
  // =========================
  Future<Widget> getBodyWidget(int index) async {
    switch (index) {

      // =========================
      // 📚 COURS
      // =========================
      case 0:
        final cours = await widget.usecaseCours.getAllCours(widget.ue);

        final currentYear = DateTime.now().year;

        final thisYear = cours.where((c) =>
            c.getDate().year == currentYear).toList();

        final old = cours.where((c) =>
            c.getDate().year != currentYear).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            section("Cette année", context),

            if (thisYear.isEmpty)
              emptyLottie("assets/images/lotties/Cloud robotics abstract.json", "Aucun cours cette année")
            else
              ...thisYear.map((c) => SectionWidget(
                    section: c,
                    usecaseCours: widget.usecaseCours,
                    onTap: () {
                      AppInjection.init();
                      Navigator.push(
                        context,
                        PageRouteBuilder(
                          pageBuilder: (_, __, ___) =>
                              AppInjection.navigationFlow.goFileCours(c),
                        ),
                      );
                    },
                  )),

            const SizedBox(height: 20),

            section("Anciens cours", context),

            if (old.isEmpty)
              emptyLottie("assets/images/lotties/Cloud robotics abstract.json", "Aucun ancien cours")
            else
              ...old.map((c) => AnciensCours(
                    section: c,
                    usecaseCours: widget.usecaseCours,
                    onTap: () {
                      AppInjection.init();
                      Navigator.push(
                        context,
                        PageRouteBuilder(
                          pageBuilder: (_, __, ___) =>
                              AppInjection.navigationFlow.goFileCours(c),
                        ),
                      );
                    },
                  )),
          ],
        );

      // =========================
      // 🧪 TP (EXAMENS)
      // =========================
      case 1:
        final examens = await widget.usecaseExamens.getAllExamensTP();

        final currentYear = DateTime.now().year;

        final thisYear = examens.where((e) =>
            e.getDate().year == currentYear).toList();

        final old = examens.where((e) =>
            e.getDate().year != currentYear).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            section("Cette année", context),

            if (thisYear.isEmpty)
              emptyLottie("assets/images/lotties/Cloud robotics abstract.json", "Aucun TP cette année")
            else
              ...thisYear.map((e) => ExamensWidget(
                    examen: e,
                    usecaseExamen: widget.usecaseExamens,
                    onTap: () {
                      AppInjection.init();
                      Navigator.push(
                        context,
                        PageRouteBuilder(
                          pageBuilder: (_, __, ___) =>
                              AppInjection.navigationFlow.goFileExamens(e),
                        ),
                      );
                    },
                  )),

            const SizedBox(height: 20),

            section("Anciens TP", context),

            if (old.isEmpty)
              emptyLottie("assets/images/lotties/Cloud robotics abstract.json", "Aucun ancien TP")
            else
              ...old.map((e) => ExamensWidget(
                    examen: e,
                    usecaseExamen: widget.usecaseExamens,
                    onTap: () {
                      AppInjection.init();
                      Navigator.push(
                        context,
                        PageRouteBuilder(
                          pageBuilder: (_, __, ___) =>
                              AppInjection.navigationFlow.goFileExamens(e),
                        ),
                      );
                    },
                  )),
          ],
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

  // =========================
  // SECTION TITLE
  // =========================
  Widget section(String text, BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      color: Colors.grey.shade200,
      child: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }

  // =========================
  // LOTTIE EMPTY
  // =========================
  Widget emptyLottie(String asset, String message) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: Column(
          children: [
            Lottie.asset(asset, height: 180),
            const SizedBox(height: 10),
            Text(message),
          ],
        ),
      ),
    );
  }


























// import 'package:flutter/material.dart';
// import 'package:lottie/lottie.dart';
// import 'package:sgcp/feature/user/Core/Presentation/Widgets/Appbar/AppBar.dart';
// import 'package:sgcp/feature/user/Core/Presentation/Widgets/Drawer/drawer.dart';
// import 'package:sgcp/feature/user/Home/Cours/Application/usecase_cours.dart';
// import 'package:sgcp/feature/user/Home/Cours/Presentation/Widgets/sectionWidget.dart';
// import 'package:sgcp/feature/user/Home/Examens/Application/usecase/usecase_Examen.dart';
// import 'package:sgcp/feature/user/Home/Examens/Presentation/widgets/examens_widget.dart';
// import 'package:sgcp/feature/user/Home/ue/Domain/entite/ue_entite.dart';
// import 'package:sgcp/feature/user/user/Application/usecase_user.dart';
// import 'package:sgcp/feature/user/Integration/core/injection_dependences.dart';

// class SectionPage extends StatefulWidget {
//   int selectedIndex;
//   final UeEntite ue;
//   final UsecaseCours usecaseCours;
//   final UsecaseExamens usecaseExamens;
//   final UsecaseUser usecaseUser;

//   SectionPage({
//     super.key,
//     this.selectedIndex = 0,
//     required this.ue,
//     required this.usecaseCours,
//     required this.usecaseExamens,
//     required this.usecaseUser,
//   });

//   @override
//   State<SectionPage> createState() => _SectionPageState();
// }

// class _SectionPageState extends State<SectionPage> {
//   int selectedIndex = 0;

//   final List<String> labels = [
//     'cours et exercices',
//     'Travaux pratique',
//     'Controle continue',
//     'Sessions normale',
//     'Sessions Rattrapage',
//     'Rapport de Stage',
//   ];

//   final List<IconData> icons = [
//     Icons.menu_book,
//     Icons.handyman,
//     Icons.folder_open,
//     Icons.wallet,
//     Icons.archive,
//     Icons.bookmark_outline_sharp,
//   ];

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       drawer: MyDrawer.hamburger(context),
//       body: CustomScrollView(
//         slivers: [
//           SliverAppBar(
//             pinned: true,
//             expandedHeight: 220,
//             title: Text(
//               "${widget.ue.getCodeUe()} : ${widget.ue.getNomUe()}",
//               style: const TextStyle(fontWeight: FontWeight.bold),
//             ),
//             centerTitle: true,
//             flexibleSpace: FlexibleSpaceBar(
//               background: Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 16),
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [

//                     const SizedBox(height: 50),

//                     // IMAGE + TEXT CENTRÉS
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [

//                         ClipRRect(
//                           borderRadius: BorderRadius.circular(10),
//                           child: Image.asset(
//                             widget.ue.getImage(),
//                             width: 60,   // plus grand
//                             height: 60,
//                             fit: BoxFit.cover,
//                           ),
//                         ),

//                         const SizedBox(width: 12),

//                         Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               widget.ue.getCodeUe(),
//                               style: const TextStyle(
//                                 fontSize: 18,
//                                 fontWeight: FontWeight.bold,
//                                 // color: Colors.white,
//                               ),
//                             ),
//                             Text(
//                               widget.ue.getNomUe(),
//                               style: const TextStyle(
//                                 fontSize: 16,
//                                 // color: Colors.white,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),

//                     const SizedBox(height: 10),

//                     // DESCRIPTION CENTRÉE
//                     Text(
//                       widget.ue.getDescription(),
//                       textAlign: TextAlign.center,
//                       style: const TextStyle(
//                         // color: Colors.white70,
//                         fontSize: 13,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             bottom: PreferredSize(
//               preferredSize: const Size.fromHeight(60),
//               child: MyAppBar(
//                 selectedIndex: selectedIndex,
//                 onTabChanged: (i) => setState(() => selectedIndex = i),
//                 labels: labels,
//                 icons: icons,
//               ),
//             ),
//           ),

//           SliverToBoxAdapter(
//             child: FutureBuilder(
//               key: ValueKey(selectedIndex),
//               future: getBodyWidget(selectedIndex),
//               builder: (context, snapshot) {
//                 if (!snapshot.hasData) {
//                   return const Center(child: CircularProgressIndicator());
//                 }
//                 return snapshot.data!;
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // =========================
//   // BODY PRINCIPAL
//   // =========================
//   Future<Widget> getBodyWidget(int index) async {
//     switch (index) {

//       // =========================
//       // 📚 COURS
//       // =========================
//       case 0:
//         final cours = await widget.usecaseCours.getAllCours(widget.ue);

//         final currentYear = DateTime.now().year;

//         final thisYear = cours.where((c) =>
//             c.getDate().year == currentYear).toList();

//         final old = cours.where((c) =>
//             c.getDate().year != currentYear).toList();

//         return Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [

//             section("Cette année", context),

//             if (thisYear.isEmpty)
//               emptyLottie("assets/images/lotties/Cloud robotics abstract.json", "Aucun cours cette année")
//             else
//               ...thisYear.map((c) => SectionWidget(
//                     section: c,
//                     usecaseCours: widget.usecaseCours,
//                     onTap: () {
//                       AppInjection.init();
//                       Navigator.push(
//                         context,
//                         PageRouteBuilder(
//                           pageBuilder: (_, __, ___) =>
//                               AppInjection.navigationFlow.goFileCours(c),
//                         ),
//                       );
//                     },
//                   )),

//             const SizedBox(height: 20),

//             section("Anciens cours", context),

//             if (old.isEmpty)
//               emptyLottie("assets/images/lotties/Cloud robotics abstract.json", "Aucun ancien cours")
//             else
//               ...old.map((c) => SectionWidget(
//                     section: c,
//                     usecaseCours: widget.usecaseCours,
//                     onTap: () {
//                       AppInjection.init();
//                       Navigator.push(
//                         context,
//                         PageRouteBuilder(
//                           pageBuilder: (_, __, ___) =>
//                               AppInjection.navigationFlow.goFileCours(c),
//                         ),
//                       );
//                     },
//                   )),
//           ],
//         );

//       // =========================
//       // 🧪 TP (EXAMENS)
//       // =========================
//       case 1:
//         final examens = await widget.usecaseExamens.getAllExamensTP();

//         final currentYear = DateTime.now().year;

//         final thisYear = examens.where((e) =>
//             e.getDate().year == currentYear).toList();

//         final old = examens.where((e) =>
//             e.getDate().year != currentYear).toList();

//         return Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [

//             section("Cette année", context),

//             if (thisYear.isEmpty)
//               emptyLottie("assets/lottie/empty.json", "Aucun TP cette année")
//             else
//               ...thisYear.map((e) => ExamensWidget(
//                     examen: e,
//                     usecaseExamen: widget.usecaseExamens,
//                     onTap: () {
//                       AppInjection.init();
//                       Navigator.push(
//                         context,
//                         PageRouteBuilder(
//                           pageBuilder: (_, __, ___) =>
//                               AppInjection.navigationFlow.goFileExamens(e),
//                         ),
//                       );
//                     },
//                   )),

//             const SizedBox(height: 20),

//             section("Anciens TP", context),

//             if (old.isEmpty)
//               emptyLottie("assets/lottie/error.json", "Aucun ancien TP")
//             else
//               ...old.map((e) => ExamensWidget(
//                     examen: e,
//                     usecaseExamen: widget.usecaseExamens,
//                     onTap: () {
//                       AppInjection.init();
//                       Navigator.push(
//                         context,
//                         PageRouteBuilder(
//                           pageBuilder: (_, __, ___) =>
//                               AppInjection.navigationFlow.goFileExamens(e),
//                         ),
//                       );
//                     },
//                   )),
//           ],
//         );

//       default:
//         return const Center(child: Text("Aucune donnée"));
//     }
//   }

//   // =========================
//   // SECTION TITLE
//   // =========================
//   Widget section(String text, BuildContext context) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(12),
//       color: Colors.grey.shade200,
//       child: Text(
//         text,
//         style: const TextStyle(fontWeight: FontWeight.bold),
//       ),
//     );
//   }

//   // =========================
//   // LOTTIE EMPTY
//   // =========================
//   Widget emptyLottie(String asset, String message) {
//     return Padding(
//       padding: const EdgeInsets.all(20),
//       child: Center(
//         child: Column(
//           children: [
//             Lottie.asset(asset, height: 180),
//             const SizedBox(height: 10),
//             Text(message),
//           ],
//         ),
//       ),
//     );
//   }
// }


// import 'package:flutter/material.dart';
// // import 'package:sgcp/feature/user/Core/Domaine/Entite/floating_boutons_Item_entiter.dart';
// import 'package:sgcp/feature/user/Core/Presentation/Widgets/Appbar/AppBar.dart';
// // import 'package:sgcp/feature/user/Core/Presentation/Widgets/Boutons/my_floationg_buttons_ue.dart';
// import 'package:sgcp/feature/user/Core/Presentation/Widgets/Drawer/drawer.dart';
// import 'package:sgcp/feature/user/Home/Cours/Application/usecase_cours.dart';
// // import 'package:sgcp/feature/user/Home/Cours/Presentation/Pages/formsAddCours.dart';
// // import 'package:sgcp/feature/user/Home/Cours/Presentation/Pages/formsAddSectionPage.dart';
// import 'package:sgcp/feature/user/Home/Cours/Presentation/Widgets/sectionWidget.dart';
// import 'package:sgcp/feature/user/Home/Examens/Application/usecase/usecase_Examen.dart';
// import 'package:sgcp/feature/user/Home/Examens/Presentation/widgets/examens_widget.dart';
// import 'package:sgcp/feature/user/Home/ue/Domain/entite/ue_entite.dart';
// import 'package:sgcp/feature/user/user/Application/usecase_user.dart';
// import 'package:sgcp/feature/user/Integration/core/injection_dependences.dart';

// class SectionPage extends StatefulWidget {
//   int selectedIndex;
//   final UeEntite ue;
//   final UsecaseCours usecaseCours;
//   final UsecaseExamens usecaseExamens;
//   final UsecaseUser usecaseUser;

//   SectionPage({
//     super.key,
//     this.selectedIndex = 0,
//     required this.ue,
//     required this.usecaseCours,
//     required this.usecaseExamens,
//     required this.usecaseUser,
//   });

//   @override
//   State<SectionPage> createState() => _SectionPageState();
// }

// class _SectionPageState extends State<SectionPage> {
//   bool isOpen = false;
//   int selectedIndex = 0;

//   // late final List<FloatingBoutonsItemEntiter> items = [
//   //   FloatingBoutonsItemEntiter(
//   //     icon: Icons.menu_book,
//   //     label: "Cours et Exercices",
//   //     onPressed: (context) {
//   //       Navigator.push(context,
//   //           MaterialPageRoute(builder: (_) => formsAddCourPage()));
//   //     },
//   //   ),
//   //   FloatingBoutonsItemEntiter(
//   //     icon: Icons.description,
//   //     label: "Examens",
//   //     onPressed: (context) {
//   //       Navigator.push(context,
//   //           MaterialPageRoute(builder: (_) => formsAddSectionPage()));
//   //     },
//   //   ),
//   //   FloatingBoutonsItemEntiter(
//   //     icon: Icons.bookmark_outline_sharp,
//   //     label: "Rapport de Stage",
//   //     onPressed: (context) {
//   //       Navigator.push(context,
//   //           MaterialPageRoute(builder: (_) => formsAddSectionPage()));
//   //     },
//   //   ),
//   // ];

//   final List<String> labels = [
//     'cours et exercices',
//     'Travaux pratique',
//     'Controle continue',
//     'Sessions normale',
//     'Sessions Rattrapage',
//     'Rapport de Stage',
//   ];

//   final List<IconData> icons = [
//     Icons.menu_book,
//     Icons.handyman,
//     Icons.folder_open,
//     Icons.wallet,
//     Icons.archive,
//     Icons.bookmark_outline_sharp,
//   ];

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       drawer: MyDrawer.hamburger(context),
      
//       // IMPORTANT : SUPPRESSION PADDING GLOBAL
//       body: CustomScrollView(
//         slivers: [

//           // ================= APPBAR UNIQUE =================
//           SliverAppBar(
//             pinned: true,
//             floating: false,
//             elevation: 0,
//             expandedHeight: 220,
//             automaticallyImplyLeading: false,

//       // HEADER QUAND COLLAPSE
//       title: Text(
//         "${widget.ue.getCodeUe()} : ${widget.ue.getNomUe()}",
//         style: const TextStyle(
//           fontWeight: FontWeight.bold,
//           color: Colors.white,
//         ),
//       ),

//       centerTitle: true,

//       // ================= HEADER EXPANDED =================
//       flexibleSpace: FlexibleSpaceBar(
//         background: Container(
//           padding: const EdgeInsets.symmetric(horizontal: 16),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [

//               const SizedBox(height: 50),

//               // IMAGE + TEXT CENTRÉS
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [

//                   ClipRRect(
//                     borderRadius: BorderRadius.circular(10),
//                     child: Image.asset(
//                       widget.ue.getImage(),
//                       width: 60,   // plus grand
//                       height: 60,
//                       fit: BoxFit.cover,
//                     ),
//                   ),

//                   const SizedBox(width: 12),

//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         widget.ue.getCodeUe(),
//                         style: const TextStyle(
//                           fontSize: 18,
//                           fontWeight: FontWeight.bold,
//                           // color: Colors.white,
//                         ),
//                       ),
//                       Text(
//                         widget.ue.getNomUe(),
//                         style: const TextStyle(
//                           fontSize: 16,
//                           // color: Colors.white,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),

//               const SizedBox(height: 10),

//               // DESCRIPTION CENTRÉE
//               Text(
//                 widget.ue.getDescription(),
//                 textAlign: TextAlign.center,
//                 style: const TextStyle(
//                   // color: Colors.white70,
//                   fontSize: 13,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),

//       // ================= TABS =================
//       bottom: PreferredSize(
//         preferredSize: const Size.fromHeight(60),
//         child: Container(
//           // color: Colors.white,
//           height: 60,
//           child: MyAppBar(
//             selectedIndex: selectedIndex,
//             onTabChanged: (i) => setState(() => selectedIndex = i),
//             labels: labels,
//             icons: icons,
//           ),
//         ),
//       ),
//     ),

//     // ================= BODY =================
//     SliverToBoxAdapter(
//       child: FutureBuilder(
//         key: ValueKey(selectedIndex),
//         future: getBodyWidget(selectedIndex),
//         builder: (context, snapshot) {
//           if (!snapshot.hasData) {
//             return const Center(child: CircularProgressIndicator());
//           }
//           return snapshot.data!;
//         },
//       ),
//     ),
//   ],
// ),

//       // floatingActionButton: MyFloatingButtonsUe(
//       //   isOpen: isOpen,
//       //   items: items,
//       //   onMainPressed: () {
//       //     setState(() => isOpen = !isOpen);
//       //   },
//       // ),
//     );
//   }

//   Future<Widget> getBodyWidget(int index) async {
//     switch (index) {
//       case 0:
//         return Column(
//           children: (await widget.usecaseCours.getAllCours(widget.ue))
//               .map((c) => SectionWidget(
//                     section: c,
//                     usecaseCours: widget.usecaseCours,
//                     onTap: () async {
//                       AppInjection.init();
//                       Navigator.push(
//                         context, 
//                         PageRouteBuilder(
//                           pageBuilder: (_, __, ___) => AppInjection.navigationFlow.goFileCours(c),
//                         )
//                       );
//                     },
//                   ))
//               .toList(),
//         );

//       case 1:
//         return Column(
//           children: (await widget.usecaseExamens.getAllExamensTP())
//               .map((e) => ExamensWidget(
//                     examen: e,
//                     usecaseExamen: widget.usecaseExamens,
//                     onTap: () async {
//                       AppInjection.init();
//                       Navigator.push(
//                         context, 
//                         PageRouteBuilder(
//                           pageBuilder: (_, __, ___) => AppInjection.navigationFlow.goFileExamens(e),
//                         )
//                       );
//                     },
//                   ))
//               .toList(),
//         );

//       case 2:
//         return Column(
//           children: (await widget.usecaseExamens.getAllExamensCC())
//               .map((e) => ExamensWidget(
//                     examen: e,
//                     usecaseExamen: widget.usecaseExamens,
//                     onTap: () async {
//                       AppInjection.init();
//                       Navigator.push(
//                         context, 
//                         PageRouteBuilder(
//                           pageBuilder: (_, __, ___) => AppInjection.navigationFlow.goFileExamens(e),
//                         )
//                       );
//                     },
//                   ))
//               .toList(),
//         );

//       case 3:
//         return Column(
//           children: (await widget.usecaseExamens.getAllExamensSN())
//               .map((e) => ExamensWidget(
//                     examen: e,
//                     usecaseExamen: widget.usecaseExamens,
//                     onTap: () async {
//                       AppInjection.init();
//                       Navigator.push(
//                         context, 
//                         PageRouteBuilder(
//                           pageBuilder: (_, __, ___) => AppInjection.navigationFlow.goFileExamens(e),
//                         )
//                       );
//                     },
//                   ))
//               .toList(),
//         );

//       case 4:
//         return Column(
//           children: (await widget.usecaseExamens.getAllExamensSR())
//               .map((e) => ExamensWidget(
//                     examen: e,
//                     usecaseExamen: widget.usecaseExamens,
//                     onTap: () async {
//                       AppInjection.init();
//                       Navigator.push(
//                         context, 
//                         PageRouteBuilder(
//                           pageBuilder: (_, __, ___) => AppInjection.navigationFlow.goFileExamens(e),
//                         )
//                       );
//                     },
//                   ))
//               .toList(),
//         );

//       case 5:
//         return Column(
//           children: (await widget.usecaseExamens.getAllExamensR())
//               .map((e) => ExamensWidget(
//                     examen: e,
//                     usecaseExamen: widget.usecaseExamens,
//                     onTap: () async {
//                       AppInjection.init();
//                       Navigator.push(
//                         context, 
//                         PageRouteBuilder(
//                           pageBuilder: (_, __, ___) => AppInjection.navigationFlow.goFileExamens(e),
//                         )
//                       );
//                     },
//                   ))
//               .toList(),
//         );

//       default:
//         return const Center(child: Text("Aucune donnée"));
//     }
//   }
// }
}