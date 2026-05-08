import 'package:flutter/material.dart';
import 'package:sgcp/feature/user/Home/Cours/Application/usecase_cours.dart';
import 'package:sgcp/feature/user/Home/Examens/Application/usecase/usecase_Examen.dart';
import 'package:sgcp/feature/user/user/Application/usecase_user.dart';
import 'package:sgcp/feature/user/Core/Presentation/Widgets/Drawer/drawer.dart';
import 'package:sgcp/feature/user/Home/Cours/Presentation/Widgets/sectionWidget.dart';
import 'package:sgcp/feature/user/Home/Examens/Presentation/widgets/examens_widget.dart';

class HomePageEnseignant extends StatefulWidget {
  final UsecaseCours usecaseCours;
  final UsecaseExamens usecaseExamens;
  final UsecaseUser usecaseUser;

  const HomePageEnseignant({
    super.key,
    required this.usecaseCours,
    required this.usecaseExamens,
    required this.usecaseUser,
  });

  @override
  State<HomePageEnseignant> createState() => _HomePageEnseignantState();
}

class _HomePageEnseignantState extends State<HomePageEnseignant> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: MyDrawer.hamburger(context),

      body: CustomScrollView(
        slivers: [

          /// =========================
          /// 🔝 HEADER
          /// =========================
          SliverAppBar(
            pinned: true,
            expandedHeight: 200,
            title: const Text("Espace Enseignant"),
            centerTitle: true,

            flexibleSpace: FlexibleSpaceBar(
              background: FutureBuilder(
                future: widget.usecaseUser.getInfosProfile(),
                builder: (context, snapshot) {

                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final user = snapshot.data!;

                  return Container(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [

                        const SizedBox(height: 40),

                        CircleAvatar(
                          radius: 35,
                          backgroundImage: AssetImage(user.getPhoto()),
                        ),

                        const SizedBox(height: 10),

                        Text(
                          "${user.getNom()} ${user.getPrenom()}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),

                        Text(user.getEmail()),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),

          /// =========================
          /// 📊 STATS
          /// =========================
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [

                  _statCard("Cours", Icons.menu_book, Colors.blue),
                  _statCard("Examens", Icons.description, Colors.orange),
                  _statCard("Etudiants", Icons.group, Colors.green),

                ],
              ),
            ),
          ),

          /// =========================
          /// ⚡ ACTIONS RAPIDES
          /// =========================
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [

                  _actionButton(Icons.add, "Ajouter cours"),
                  _actionButton(Icons.note_add, "Ajouter examen"),
                  _actionButton(Icons.qr_code, "Scanner"),
                  _actionButton(Icons.analytics, "Statistiques"),

                ],
              ),
            ),
          ),

          /// =========================
          /// 📚 COURS RECENTS
          /// =========================
          SliverToBoxAdapter(
            child: _sectionTitle("Cours récents"),
          ),

          // SliverToBoxAdapter(
          //   child: FutureBuilder(
          //     future: widget.usecaseCours.getAllCours(null),
          //     builder: (context, snapshot) {

          //       if (!snapshot.hasData) {
          //         return const Center(child: CircularProgressIndicator());
          //       }

          //       final cours = snapshot.data!;

          //       if (cours.isEmpty) {
          //         return _empty("Aucun cours");
          //       }

          //       return Column(
          //         children: cours.take(3).map((c) => SectionWidget(
          //           section: c,
          //           usecaseCours: widget.usecaseCours,
          //         )).toList(),
          //       );
          //     },
          //   ),
          // ),

          /// =========================
          /// 🧪 EXAMENS RECENTS
          /// =========================
          SliverToBoxAdapter(
            child: _sectionTitle("Examens récents"),
          ),

          SliverToBoxAdapter(
            child: FutureBuilder(
              future: widget.usecaseExamens.getAllExamensTP(),
              builder: (context, snapshot) {

                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final examens = snapshot.data!;

                if (examens.isEmpty) {
                  return _empty("Aucun examen");
                }

                return Column(
                  children: examens.take(3).map((e) => ExamensWidget(
                    examen: e,
                    usecaseExamen: widget.usecaseExamens,
                  )).toList(),
                );
              },
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 30)),
        ],
      ),
    );
  }

  /// =========================
  /// 🎯 STAT CARD
  /// =========================
  Widget _statCard(String title, IconData icon, Color color) {
    return Container(
      width: 100,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 5),
          Text(title),
        ],
      ),
    );
  }

  /// =========================
  /// ⚡ ACTION BUTTON
  /// =========================
  Widget _actionButton(IconData icon, String label) {
    return InkWell(
      onTap: () {},
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        width: 140,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon),
            const SizedBox(height: 6),
            Text(label, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  /// =========================
  /// 🏷️ SECTION TITLE
  /// =========================
  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
    );
  }

  /// =========================
  /// 📭 EMPTY
  /// =========================
  Widget _empty(String message) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Center(child: Text(message)),
    );
  }
}