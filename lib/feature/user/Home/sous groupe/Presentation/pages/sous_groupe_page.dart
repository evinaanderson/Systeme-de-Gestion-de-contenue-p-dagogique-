// ============================================================
// sous_groupe_page.dart — SGCP v3
// Interface : SliverAppBar avec image groupe + barre de recherche
//   - Bouton modifier le groupe dans l'AppBar (actions)
//   - Recherche filtrée en temps réel
//   - Lottie si aucun sous-groupe
//   - SousGroupeWidget pour chaque item
//   - FAB "Nouveau sous-groupe"
// ============================================================

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import 'package:sgcp/feature/user/Home/files/Presentation/Pages/fichiers_sous_groupe_page.dart';
import 'package:sgcp/feature/user/Home/groupe/Application/usecase/usecase_groupe.dart';
import 'package:sgcp/feature/user/Home/groupe/Domain/Entite/groupes_entiter.dart';
import 'package:sgcp/feature/user/Home/sous%20groupe/Domain/Entite/sous_groupe_entiter.dart';
import 'package:sgcp/feature/user/Home/sous%20groupe/Presentation/widgets/sous_groupe_widget.dart';

class SousGroupePage extends StatefulWidget {
  final GroupesEntiter groupeEntiter;
  final UsecaseGroupe  usecaseGroupe;

  const SousGroupePage({
    super.key,
    required this.groupeEntiter,
    required this.usecaseGroupe,
  });

  @override
  State<SousGroupePage> createState() => _SousGroupePageState();
}

class _SousGroupePageState extends State<SousGroupePage> {
  late Future<List<SousGroupeEntiter>> _futureSousGroupes;
  List<SousGroupeEntiter> _allSousGroupes   = [];
  List<SousGroupeEntiter> _filteredSousGroupes = [];

  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSousGroupes();
    _searchCtrl.addListener(_onSearch);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _loadSousGroupes() {
    setState(() {
      _futureSousGroupes = widget.usecaseGroupe
          .getSousGroupesTyped(widget.groupeEntiter.id)
          .then((list) {
            _allSousGroupes      = list;
            _filteredSousGroupes = list;
            return list;
          });
    });
  }

  void _onSearch() {
    final q = _searchCtrl.text.trim().toLowerCase();
    setState(() {
      _filteredSousGroupes = q.isEmpty
          ? _allSousGroupes
          : _allSousGroupes.where((sg) =>
              sg.libelle.toLowerCase().contains(q) ||
              sg.description.toLowerCase().contains(q)).toList();
    });
  }

  Future<void> _goToAddSousGroupe() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            widget.usecaseGroupe.goToAddSousGroupePage(widget.groupeEntiter),
      ),
    );
    if (result == true) _loadSousGroupes();
  }

  void _openFichiersSousGroupe(SousGroupeEntiter sg) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FichiersSousGroupePage(
          sousGroupe:    sg,
          usecaseGroupe: widget.usecaseGroupe,
        ),
      ),
    );
  }

  // ── Image du groupe ──────────────────────────────────────
  Widget _buildGroupeImage(String imagePath, {double size = 56}) {
    const radius = BorderRadius.all(Radius.circular(12));
    if (imagePath.startsWith('/') || imagePath.startsWith('file://')) {
      final file = imagePath.startsWith('file://')
          ? File(imagePath.replaceFirst('file://', ''))
          : File(imagePath);
      return ClipRRect(
        borderRadius: radius,
        child: Image.file(file,
          width: size, height: size, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _defaultGroupeImage(size, radius),
        ),
      );
    }
    return ClipRRect(
      borderRadius: radius,
      child: Image.asset(
        imagePath.isNotEmpty
            ? imagePath
            : 'assets/images/default/Etudiant/DefaultGroupe/Groupe.jpeg',
        width: size, height: size, fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _defaultGroupeImage(size, radius),
      ),
    );
  }

  Widget _defaultGroupeImage(double size, BorderRadius radius) =>
      ClipRRect(
        borderRadius: radius,
        child: Image.asset(
          'assets/images/default/Etudiant/DefaultGroupe/Groupe.jpeg',
          width: size, height: size, fit: BoxFit.cover,
        ),
      );

  // ════════════════════════════════════════════════════════
  // BUILD
  // ════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    final theme   = Theme.of(context);
    final primary = theme.primaryColor;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      body: NestedScrollView(
        headerSliverBuilder: (ctx, _) => [
          SliverAppBar(
            pinned:          true,
            floating:        false,
            expandedHeight:  220,
            backgroundColor: primary,
            foregroundColor: Colors.white,
            // Titre collapsé
            title: Text(
              widget.groupeEntiter.titre,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize:   16,
              ),
            ),
            // ── Bouton modifier (AppBar actions) ──────────
            actions: [
              IconButton(
                tooltip:   'Modifier le groupe',
                icon:      const Icon(Icons.edit_outlined),
                onPressed: () async {
                  final result = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => widget.usecaseGroupe
                          .goToUpdateGroupePage(widget.groupeEntiter),
                    ),
                  );
                  if (result == true) _loadSousGroupes();
                },
              ),
            ],
            // ── Header expandé ────────────────────────────
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: primary,
                padding: const EdgeInsets.fromLTRB(16, 56, 16, 12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        _buildGroupeImage(widget.groupeEntiter.getImage()),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.groupeEntiter.getTitre(),
                                style: const TextStyle(
                                  color:      Colors.white,
                                  fontSize:   18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (widget.groupeEntiter.getDescription().isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  widget.groupeEntiter.getDescription(),
                                  maxLines:  2,
                                  overflow:  TextOverflow.ellipsis,
                                  style:     const TextStyle(
                                    color:   Colors.white70,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.folder_outlined,
                                      size: 13, color: Colors.white60),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${widget.groupeEntiter.getNombreSousGroupe()} sous-groupe(s)',
                                    style: const TextStyle(
                                      color:    Colors.white60,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            // ── Barre de recherche ────────────────────────
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(60),
              child: Container(
                color: primary,
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                child: Row(
                  children: [
                    // Champ de recherche
                    Expanded(
                      child: Container(
                        height: 40,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color:        Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.search,
                                size: 18, color: Colors.white70),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextFormField(
                                controller: _searchCtrl,
                                style: const TextStyle(
                                  color: Colors.white, fontSize: 14),
                                decoration: const InputDecoration(
                                  hintText:  'Rechercher un sous-groupe...',
                                  hintStyle: TextStyle(
                                    color: Colors.white54, fontSize: 13),
                                  border:    InputBorder.none,
                                  isDense:   true,
                                ),
                              ),
                            ),
                            if (_searchCtrl.text.isNotEmpty)
                              GestureDetector(
                                onTap: () {
                                  _searchCtrl.clear();
                                  setState(() {});
                                },
                                child: const Icon(Icons.close,
                                    size: 16, color: Colors.white70),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Bouton recherche
                    Container(
                      height: 40,
                      width:  40,
                      decoration: BoxDecoration(
                        color:        Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        icon: const Icon(Icons.search,
                            color: Colors.white, size: 20),
                        onPressed: _onSearch,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
        // ── Body ─────────────────────────────────────────
        body: FutureBuilder<List<SousGroupeEntiter>>(
          future: _futureSousGroupes,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(
                child: Text('Erreur : ${snapshot.error}',
                    style: const TextStyle(color: Colors.red)),
              );
            }

            if (_filteredSousGroupes.isEmpty) {
              return _EmptyLottie(
                message: _searchCtrl.text.isNotEmpty
                    ? 'Aucun résultat pour "${_searchCtrl.text}"'
                    : 'Aucun sous-groupe créé.\nAppuyez sur + pour commencer.',
                onAdd: _searchCtrl.text.isEmpty ? _goToAddSousGroupe : null,
              );
            }

            return RefreshIndicator(
              onRefresh: () async => _loadSousGroupes(),
              child: ListView.builder(
                padding: const EdgeInsets.only(top: 8, bottom: 100),
                itemCount:   _filteredSousGroupes.length,
                itemBuilder: (context, index) {
                  final sg = _filteredSousGroupes[index];
                  return SousGroupeWidget(
                    sousGroupe:    sg,
                    usecaseGroupe: widget.usecaseGroupe,
                    onRefresh:     _loadSousGroupes,
                    onTap: () => _openFichiersSousGroupe(sg),
                  );
                },
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _goToAddSousGroupe,
        icon:      const Icon(Icons.create_new_folder_outlined),
        label:     const Text('Nouveau sous-groupe'),
      ),
    );
  }
}

// ── Lottie état vide ─────────────────────────────────────────
class _EmptyLottie extends StatelessWidget {
  final String    message;
  final VoidCallback? onAdd;
  const _EmptyLottie({required this.message, this.onAdd});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Lottie.asset(
            'assets/images/lotties/Cloud robotics abstract.json',
            height: 180,
          ),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize:   14,
              color:      Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (onAdd != null) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: onAdd,
              icon:  const Icon(Icons.add),
              label: const Text('Créer un sous-groupe'),
            ),
          ],
        ],
      ),
    ),
  );
}



















































// // ============================================================
// // sous_groupe_page.dart — SGCP v2
// // Utilise SousGroupeWidget (et non GroupeWidget)
// // Affiche la liste des sous-groupes d'un groupe donné.
// // FAB → formulaire d'ajout de sous-groupe
// // ============================================================

// import 'package:flutter/material.dart';
// import 'package:sgcp/feature/user/Home/files/Presentation/Pages/fichiers_sous_groupe_page.dart';
// import 'package:sgcp/feature/user/Home/groupe/Application/usecase/usecase_groupe.dart';
// import 'package:sgcp/feature/user/Home/groupe/Domain/Entite/groupes_entiter.dart';
// import 'package:sgcp/feature/user/Home/sous%20groupe/Domain/Entite/sous_groupe_entiter.dart';
// // import 'package:sgcp/feature/user/Home/sous%20groupe/Presentation/Widgets/sous_groupe_widget.dart';

// // Page qui liste les FICHIERS d'un sous-groupe
// // import 'package:sgcp/feature/user/Home/fichiers%20sous%20groupe/Presentation/Pages/fichiers_sous_groupe_page.dart';
// import 'package:sgcp/feature/user/Home/sous%20groupe/Presentation/widgets/sous_groupe_widget.dart';

// class SousGroupePage extends StatefulWidget {
//   final GroupesEntiter groupeEntiter;
//   final UsecaseGroupe  usecaseGroupe;

//   const SousGroupePage({
//     super.key,
//     required this.groupeEntiter,
//     required this.usecaseGroupe,
//   });

//   @override
//   State<SousGroupePage> createState() => _SousGroupePageState();
// }

// class _SousGroupePageState extends State<SousGroupePage> {
//   late Future<List<SousGroupeEntiter>> _futureSousGroupes;

//   @override
//   void initState() {
//     super.initState();
//     _loadSousGroupes();
//   }

//   void _loadSousGroupes() {
//     setState(() {
//       _futureSousGroupes = widget.usecaseGroupe
//           .getSousGroupesTyped(widget.groupeEntiter.id);
//     });
//   }

//   // ── Ouvre le formulaire d'ajout ──────────────────────────
//   Future<void> _goToAddSousGroupe() async {
//     final result = await Navigator.push<bool>(
//       context,
//       MaterialPageRoute(
//         builder: (_) =>
//             widget.usecaseGroupe.goToAddSousGroupePage(widget.groupeEntiter),
//       ),
//     );
//     if (result == true) _loadSousGroupes();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);

//     return Scaffold(
//       backgroundColor: const Color(0xFFF4F6F8),
//       appBar: AppBar(
//         backgroundColor: theme.primaryColor,
//         foregroundColor: Colors.white,
//         title: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text(
//               'Sous-groupes',
//               style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//             ),
//             Text(
//               widget.groupeEntiter.titre,
//               style: const TextStyle(fontSize: 11, color: Colors.white70),
//             ),
//           ],
//         ),
//         actions: [
//           // Bouton modifier le groupe
//           IconButton(
//             tooltip: 'Modifier le groupe',
//             icon: const Icon(Icons.edit_outlined),
//             onPressed: () async {
//               final result = await Navigator.push<bool>(
//                 context,
//                 MaterialPageRoute(
//                   builder: (_) => widget.usecaseGroupe
//                       .goToUpdateGroupePage(widget.groupeEntiter),
//                 ),
//               );
//               if (result == true) setState(() {});
//             },
//           ),
//         ],
//       ),
//       body: FutureBuilder<List<SousGroupeEntiter>>(
//         future: _futureSousGroupes,
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           }
//           if (snapshot.hasError) {
//             return Center(child: Text('Erreur : ${snapshot.error}'));
//           }
//           final sousGroupes = snapshot.data ?? [];
//           if (sousGroupes.isEmpty) {
//             return _EmptyState(onAdd: _goToAddSousGroupe);
//           }
//           return RefreshIndicator(
//             onRefresh: () async => _loadSousGroupes(),
//             child: ListView.builder(
//               padding: const EdgeInsets.symmetric(vertical: 8),
//               itemCount: sousGroupes.length,
//               itemBuilder: (context, index) {
//                 final sg = sousGroupes[index];
//                 return SousGroupeWidget(
//                   sousGroupe:    sg,
//                   usecaseGroupe: widget.usecaseGroupe,
//                   onRefresh:     _loadSousGroupes,
//                   onTap: () => _openFichiersSousGroupe(context, sg),
//                 );
//               },
//             ),
//           );
//         },
//       ),
//       floatingActionButton: FloatingActionButton.extended(
//         onPressed: _goToAddSousGroupe,
//         icon:  const Icon(Icons.create_new_folder_outlined),
//         label: const Text('Nouveau sous-groupe'),
//       ),
//     );
//   }

//   void _openFichiersSousGroupe(BuildContext context, SousGroupeEntiter sg) {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => FichiersSousGroupePage(
//           sousGroupe:    sg,
//           usecaseGroupe: widget.usecaseGroupe,
//         ),
//       ),
//     );
//   }
// }

// // ── État vide ────────────────────────────────────────────────
// class _EmptyState extends StatelessWidget {
//   final VoidCallback onAdd;
//   const _EmptyState({required this.onAdd});

//   @override
//   Widget build(BuildContext context) => Center(
//     child: Column(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Icon(Icons.folder_open_outlined,
//             size: 72, color: Colors.grey.shade300),
//         const SizedBox(height: 12),
//         Text(
//           'Aucun sous-groupe',
//           style: TextStyle(
//             fontSize: 16,
//             color: Colors.grey.shade500,
//             fontWeight: FontWeight.w500,
//           ),
//         ),
//         const SizedBox(height: 8),
//         TextButton.icon(
//           onPressed: onAdd,
//           icon:  const Icon(Icons.add),
//           label: const Text('Créer un sous-groupe'),
//         ),
//       ],
//     ),
//   );
// }





































// import 'dart:io';

// import 'package:flutter/material.dart';
// import 'package:sgcp/feature/user/Core/Presentation/Widgets/Drawer/drawer.dart';
// import 'package:sgcp/feature/user/Home/groupe/Application/usecase/usecase_groupe.dart';
// import 'package:sgcp/feature/user/Home/groupe/Domain/Entite/groupes_entiter.dart';
// import 'package:sgcp/feature/user/Home/groupe/Presentation/Widgets/groupe_widget.dart';
// import 'package:sgcp/feature/user/Home/sous%20groupe/Presentation/pages/form_add_sous_groupe.dart';
// import 'package:sgcp/feature/user/user/Application/usecase_user.dart';
// import 'package:sgcp/feature/user/Integration/core/injection_dependences.dart';

// class SousGroupePage extends StatefulWidget {
//   // final UsecaseUser usecaseUser;
//   final GroupesEntiter groupeEntiter;
//   final UsecaseGroupe usecaseGroupe;

//   const SousGroupePage({
//     super.key,
//     required this.groupeEntiter,
//     // required this.usecaseUser,
//     required this.usecaseGroupe,
//   });

//   @override
//   State<SousGroupePage> createState() => _SousGroupePageState();
// }




// class _SousGroupePageState extends State<SousGroupePage> {
//   bool isOpen = false;
//   final searchController = TextEditingController();

//   // ── Choix du widget image selon le type de chemin ─────────
//   Widget _buildImage(String imagePath) {
//     const double size = 52;
//     const radius      = BorderRadius.all(Radius.circular(10));

//     // Chemin absolu → fichier local
//     if (imagePath.startsWith('/') || imagePath.startsWith('file://')) {
//       final file = imagePath.startsWith('file://')
//           ? File(imagePath.replaceFirst('file://', ''))
//           : File(imagePath);

//       return ClipRRect(
//         borderRadius: radius,
//         child: Image.file(
//           file,
//           width:  size,
//           height: size,
//           fit:    BoxFit.cover,
//           errorBuilder: (_, __, ___) => _defaultImage(size, radius),
//         ),
//       );
//     }

//     // Asset Flutter (assets/...)
//     return ClipRRect(
//       borderRadius: radius,
//       child: Image.asset(
//         imagePath.isNotEmpty
//             ? imagePath
//             : 'assets/images/default/Etudiant/DefaultGroupe/Groupe.jpeg',
//         width:  size,
//         height: size,
//         fit:    BoxFit.cover,
//         errorBuilder: (_, __, ___) => _defaultImage(size, radius),
//       ),
//     );
//   }

//   Widget _defaultImage(double size, BorderRadius radius) {
//     return ClipRRect(
//       borderRadius: radius,
//       child: Image.asset(
//         'assets/images/default/Etudiant/DefaultGroupe/Groupe.jpeg',
//         width:  size,
//         height: size,
//         fit:    BoxFit.cover,
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       drawer: MyDrawer(),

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
//             // HEADER QUAND COLLAPSE
//             title: Text(
//               "${widget.groupeEntiter.getTitre()} ",
//               style: const TextStyle(
//                 fontWeight: FontWeight.bold,
//                 // color: Colors.white,
//               ),
//             ),

//             centerTitle: true,

//             // ================= HEADER EXPANDED =================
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
//                           child: _buildImage( widget.groupeEntiter.getImage()),
//                         ),

//                         const SizedBox(width: 12),

//                         Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               widget.groupeEntiter.getTitre(),
//                               style: const TextStyle(
//                                 fontSize: 18,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                             Text(
//                               widget.groupeEntiter.getDescription(),
//                               style: const TextStyle(
//                                 fontSize: 16,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),

//                     // const SizedBox(height: 10),

//                     // // DESCRIPTION CENTRÉE
//                     // Text(
//                     //   widget.groupesEntiter.getDescription(),
//                     //   textAlign: TextAlign.center,
//                     //   style: const TextStyle(
//                     //     // color: Colors.white70,
//                     //     fontSize: 13,
//                     //   ),
//                     // ),
//                   ],
//                 ),
//               ),
//             ),

//             // ================= TABS =================
//               bottom: PreferredSize(
//                 preferredSize: const Size.fromHeight(70),
//                 child: Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//                   child: Row(
//                     children: [

//                       /// 🔍 SEARCH FIELD PRO
//                       Expanded(
//                         child: Container(
//                           height: 42,
//                           padding: const EdgeInsets.symmetric(horizontal: 12),
//                           decoration: BoxDecoration(
//                             color: Colors.grey.shade200,
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           child: Row(
//                             children: [

//                               const Icon(Icons.search, size: 18),

//                               const SizedBox(width: 8),

//                               Expanded(
//                                 child: TextFormField(
//                                   controller: searchController,
//                                   decoration: const InputDecoration(
//                                     hintText: "Rechercher...",
//                                     border: InputBorder.none,
//                                     isDense: true,
//                                   ),
//                                 ),
//                               ),

//                               if (searchController.text.isNotEmpty)
//                                 GestureDetector(
//                                   onTap: () {
//                                     searchController.clear();
//                                     setState(() {});
//                                   },
//                                   child: const Icon(Icons.close, size: 18),
//                                 ),
//                             ],
//                           ),
//                         ),
//                       ),

//                       const SizedBox(width: 10),

//                       /// 🔘 ICON ACTION
//                       Container(
//                         decoration: BoxDecoration(
//                           color: Colors.black,
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                         child: IconButton(
//                           icon: const Icon(Icons.search, color: Colors.white),
//                           onPressed: () {},
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//           ),

//           // ================= BODY =================
//           SliverToBoxAdapter(
//             child: FutureBuilder(
//               future: getBodyWidget(),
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

//       floatingActionButton: FloatingActionButton(
//         child: Icon(Icons.add),
//         onPressed: () => Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (_) => FormsAddSousGroupePage(
//                   groupesEntiter: widget.groupeEntiter, 
//                   usecaseGroupe: widget.usecaseGroupe,
//                 ),
//               ),
//             ),
//       ),
//     );
//   }

//   Future<Widget> getBodyWidget() async {
//     return Column(
//       children: (

//         await widget.usecaseGroupe.getAllSousGroupe(widget.groupeEntiter))
//           .map(
//             (c) => GroupeWidget(
//               groupe: c,
//               usecaseGroupe: widget.usecaseGroupe,
//               onTap: () async {
//                 AppInjection.init();
//                 Navigator.push(
//                   context, 
//                   PageRouteBuilder(
//                     pageBuilder: (_, __, ___) => AppInjection.navigationFlow.goFileOfSousGroupe(widget.groupeEntiter),
//                   )
//                 );
//               },
//             ),
//           )
//           .toList(),
//     );
//   }
// }
