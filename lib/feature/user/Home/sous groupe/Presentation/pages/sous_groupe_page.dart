import 'package:flutter/material.dart';
// import 'package:sgcp/feature/user/Etudiant/Core/Presentation/Widgets/Appbar/AppBar.dart';
// import 'package:sgcp/feature/user/Etudiant/Core/Presentation/Widgets/Boutons/my_floationg_buttons_ue.dart';
import 'package:sgcp/feature/user/Core/Presentation/Widgets/Drawer/drawer.dart';
// import 'package:sgcp/feature/user/Home/files/injection_dependence_file.dart';
import 'package:sgcp/feature/user/Home/groupe/Application/usecase/usecase_groupe.dart';
import 'package:sgcp/feature/user/Home/groupe/Domain/Entite/groupes_entiter.dart';
import 'package:sgcp/feature/user/Home/groupe/Presentation/Widgets/groupe_widget.dart';
import 'package:sgcp/feature/user/user/Application/usecase_user.dart';
import 'package:sgcp/feature/user/Integration/core/injection_dependences.dart';

class SousGroupePage extends StatefulWidget {
  final UsecaseUser usecaseUser;
  final GroupesEntiter groupesEntiter;
  final UsecaseGroupe usecaseGroupe;

  const SousGroupePage({
    super.key,
    required this.groupesEntiter,
    required this.usecaseUser,
    required this.usecaseGroupe,
  });

  @override
  State<SousGroupePage> createState() => _SousGroupePageState();
}

class _SousGroupePageState extends State<SousGroupePage> {
  bool isOpen = false;
  final searchController = TextEditingController();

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
              "${widget.groupesEntiter.getTitre()} ",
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
                            widget.groupesEntiter.getImage(),
                            width: 60, // plus grand
                            height: 60,
                            fit: BoxFit.cover,
                          ),
                        ),

                        const SizedBox(width: 12),

                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.groupesEntiter.getTitre(),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                // color: Colors.white,
                              ),
                            ),
                            Text(
                              widget.groupesEntiter.getDescription(),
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
                      widget.groupesEntiter.getDescription(),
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
                preferredSize: const Size.fromHeight(70),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Row(
                    children: [

                      /// 🔍 SEARCH FIELD PRO
                      Expanded(
                        child: Container(
                          height: 42,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [

                              const Icon(Icons.search, size: 18),

                              const SizedBox(width: 8),

                              Expanded(
                                child: TextFormField(
                                  controller: searchController,
                                  decoration: const InputDecoration(
                                    hintText: "Rechercher...",
                                    border: InputBorder.none,
                                    isDense: true,
                                  ),
                                ),
                              ),

                              if (searchController.text.isNotEmpty)
                                GestureDetector(
                                  onTap: () {
                                    searchController.clear();
                                    setState(() {});
                                  },
                                  child: const Icon(Icons.close, size: 18),
                                ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(width: 10),

                      /// 🔘 ICON ACTION
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.search, color: Colors.white),
                          onPressed: () {},
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ),

          // ================= BODY =================
          SliverToBoxAdapter(
            child: FutureBuilder(
              future: getBodyWidget(),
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

      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () {},
      ),
    );
  }

  Future<Widget> getBodyWidget() async {
    return Column(
      children: (

        await widget.usecaseGroupe.getAllSousGroupe(widget.groupesEntiter))
          .map(
            (c) => GroupeWidget(
              groupe: c,
              usecaseGroupe: widget.usecaseGroupe,
              onTap: () async {
                AppInjection.init();
                Navigator.push(
                  context, 
                  PageRouteBuilder(
                    pageBuilder: (_, __, ___) => AppInjection.navigationFlow.goFileOfSousGroupe(widget.groupesEntiter),
                  )
                );
              },
            ),
          )
          .toList(),
    );
  }
}
