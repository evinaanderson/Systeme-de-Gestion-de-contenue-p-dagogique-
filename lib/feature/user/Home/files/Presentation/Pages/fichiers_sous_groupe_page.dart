// ============================================================
// fichiers_sous_groupe_page.dart — SGCP v4
// Interface similaire à FilePage :
//   - SliverAppBar avec image du sous-groupe + info
//   - Onglets par type (PDF / Images / Audio / Vidéo / Archive / Autres)
//   - Lottie si aucun fichier
//   - Sélection multiple conservée (long press)
//   - FAB "Ajouter des fichiers" conservé
// ============================================================

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:lottie/lottie.dart';

import 'package:sgcp/feature/user/Home/files/injection_dependence_file.dart';
import 'package:sgcp/feature/user/Home/groupe/Application/usecase/usecase_groupe.dart';
import 'package:sgcp/feature/user/Home/sous%20groupe/Domain/Entite/sous_groupe_entiter.dart';
import 'package:sgcp/feature/user/Home/files/Application/usecase/usecase_data_file.dart';
import 'package:sgcp/feature/user/Home/files/Domain/Entite/file_entiter.dart';
import 'package:sgcp/feature/user/Home/files/Presentation/Widgets/files_widget.dart';
import 'package:sgcp/feature/user/Home/groupe/Domain/Entite/groupes_entiter.dart';

// ── Onglets ──────────────────────────────────────────────────
const _kTabs = [
  _TabInfo('PDF',      Icons.picture_as_pdf_outlined, 'document'),
  _TabInfo('Images',   Icons.image_outlined,           'image'),
  _TabInfo('Audio',    Icons.headphones_outlined,      'audio'),
  _TabInfo('Vidéo',    Icons.movie_outlined,           'video'),
  _TabInfo('Archives', Icons.archive_outlined,         'archive'),
  _TabInfo('Autres',   Icons.folder_outlined,          'autre'),
];

class _TabInfo {
  final String label;
  final IconData icon;
  final String type;
  const _TabInfo(this.label, this.icon, this.type);
}

class FichiersSousGroupePage extends StatefulWidget {
  final SousGroupeEntiter sousGroupe;
  final UsecaseGroupe     usecaseGroupe;

  const FichiersSousGroupePage({
    super.key,
    required this.sousGroupe,
    required this.usecaseGroupe,
  });

  @override
  State<FichiersSousGroupePage> createState() =>
      _FichiersSousGroupePageState();
}

class _FichiersSousGroupePageState extends State<FichiersSousGroupePage>
    with SingleTickerProviderStateMixin {

  late final UsecaseDataFile _usecaseFile =
      InjectionUsecaseFile.usecaseDataFile;
  late final TabController _tabCtrl =
      TabController(length: _kTabs.length, vsync: this);

  List<FileEntite> _fichiers = [];
  bool             _loading  = true;
  String?          _error;

  final Set<int> _selection = {};
  bool get _selectionMode => _selection.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _loadFichiers();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  // ── Chargement ──────────────────────────────────────────
  Future<void> _loadFichiers() async {
    setState(() { _loading = true; _error = null; });
    try {
      final ge = GroupesEntiter(
        id:               widget.sousGroupe.id,
        titre:            widget.sousGroupe.libelle,
        description:      widget.sousGroupe.description,
        image:            widget.sousGroupe.image,
        path:             widget.sousGroupe.folder,
        numberSousGroupe: 0,
      );
      final list = await _usecaseFile.getAllFileForSousGroupe(ge);
      if (mounted) setState(() { _fichiers = list; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); _loading = false; });
    }
  }

  // ── Sélection ───────────────────────────────────────────
  void _toggleSelection(FileEntite file) {
    setState(() {
      if (_selection.contains(file.getId())) {
        _selection.remove(file.getId());
      } else {
        _selection.add(file.getId());
      }
    });
  }

  void _clearSelection() => setState(() => _selection.clear());

  // ── Suppression ─────────────────────────────────────────
  Future<void> _deleteSelected() async {
    final selected = _fichiers
        .where((f) => _selection.contains(f.getId()))
        .toList();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title:   const Text('Supprimer ?'),
        content: Text('${selected.length} fichier(s) seront supprimés.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer',
                style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    for (final f in selected) {
      await _usecaseFile.deleteFile(f);
    }
    _clearSelection();
    await _loadFichiers();
  }

  // ── Ajout ────────────────────────────────────────────────
  Future<void> _addFichiers() async {
    final result = await FilePicker.pickFiles(
      allowMultiple: true,
      type:          FileType.any,
    );
    if (result == null || result.files.isEmpty) return;

    final paths = result.files
        .where((f) => f.path != null)
        .map((f) => f.path!)
        .toList();

    final success = await widget.usecaseGroupe.addFichiersToSousGroupe(
      idSousGroupe:  widget.sousGroupe.id,
      fichiersPaths: paths,
      context:       context,
    );
    if (success) await _loadFichiers();
  }

  // ── Image du sous-groupe ─────────────────────────────────
  Widget _buildCoverImage() {
    const h = 160.0;
    final img = widget.sousGroupe.image;

    if (img.isNotEmpty && !img.startsWith('assets/')) {
      return Image.file(
        File(img),
        width:  double.infinity,
        height: h,
        fit:    BoxFit.cover,
        errorBuilder: (_, __, ___) => _assetCover(h),
      );
    }
    return _assetCover(h);
  }

  Widget _assetCover(double h) => Image.asset(
    widget.sousGroupe.image.isNotEmpty
        ? widget.sousGroupe.image
        : 'assets/images/default/Etudiant/DefaultGroupe/Groupe.jpeg',
    width:  double.infinity,
    height: h,
    fit:    BoxFit.cover,
    errorBuilder: (_, __, ___) => Container(
      width:  double.infinity,
      height: h,
      color:  const Color(0xFFE8EDF2),
      child:  const Icon(Icons.folder_special_outlined,
                size: 52, color: Color(0xFFB0BEC5)),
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
      body: _selectionMode
          ? _buildSelectionScaffold(primary)
          : _buildNormalScaffold(primary),
      floatingActionButton: _selectionMode
          ? null
          : FloatingActionButton.extended(
              onPressed:   _addFichiers,
              icon:        const Icon(Icons.attach_file),
              label:       const Text('Ajouter des fichiers'),
              backgroundColor: primary,
            ),
    );
  }

  // ── Mode normal : SliverAppBar + onglets ─────────────────
  Widget _buildNormalScaffold(Color primary) {
    return NestedScrollView(
      headerSliverBuilder: (context, _) => [
        SliverAppBar(
          pinned:         true,
          floating:       false,
          expandedHeight: 220,
          backgroundColor: primary,
          foregroundColor: Colors.white,
          title: Text(
            widget.sousGroupe.libelle,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize:   16,
            ),
          ),
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(
              fit: StackFit.expand,
              children: [
                _buildCoverImage(),
                // Dégradé pour lisibilité
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end:   Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        primary.withOpacity(0.85),
                      ],
                    ),
                  ),
                ),
                // Info sous-groupe en bas
                Positioned(
                  bottom: 12,
                  left:   16,
                  right:  16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.sousGroupe.libelle,
                        style: const TextStyle(
                          color:      Colors.white,
                          fontSize:   18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (widget.sousGroupe.description.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          widget.sousGroupe.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color:    Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                      const SizedBox(height: 4),
                      Text(
                        '${_fichiers.length} fichier(s)',
                        style: const TextStyle(
                          color:    Colors.white60,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottom: _buildTabBar(),
        ),
      ],
      body: _buildTabBarView(),
    );
  }

  // ── Mode sélection : AppBar simple ───────────────────────
  Widget _buildSelectionScaffold(Color primary) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon:      const Icon(Icons.close),
          onPressed: _clearSelection,
        ),
        title: Text('${_selection.length} sélectionné(s)'),
        actions: [
          IconButton(
            tooltip:   'Supprimer',
            icon:      const Icon(Icons.delete_outline),
            onPressed: _deleteSelected,
          ),
        ],
      ),
      body: _buildTabBarView(),
    );
  }

  // ── TabBar ───────────────────────────────────────────────
  PreferredSizeWidget _buildTabBar() => PreferredSize(
    preferredSize: const Size.fromHeight(48),
    child: TabBar(
      controller:      _tabCtrl,
      isScrollable:    true,
      indicatorColor:  Colors.white,
      labelColor:      Colors.white,
      unselectedLabelColor: Colors.white60,
      tabs: _kTabs.map((t) => Tab(
        child: Row(
          children: [
            Icon(t.icon, size: 16),
            const SizedBox(width: 4),
            Text(t.label, style: const TextStyle(fontSize: 13)),
          ],
        ),
      )).toList(),
    ),
  );

  // ── TabBarView ───────────────────────────────────────────
  Widget _buildTabBarView() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(
        child: Text('Erreur : $_error',
            style: const TextStyle(color: Colors.red)),
      );
    }

    return TabBarView(
      controller: _tabCtrl,
      children:   _kTabs.map((t) => _buildTabContent(t)).toList(),
    );
  }

  Widget _buildTabContent(_TabInfo tab) {
    final filtered = _usecaseFile.filterFilesByType(_fichiers, tab.type);

    if (filtered.isEmpty) {
      return _EmptyLottie(
        message: 'Aucun fichier ${tab.label.toLowerCase()}',
      );
    }

    return RefreshIndicator(
      onRefresh: _loadFichiers,
      child: ListView.builder(
        padding:     const EdgeInsets.only(top: 8, bottom: 100),
        itemCount:   filtered.length,
        itemBuilder: (context, index) {
          final file     = filtered[index];
          final selected = _selection.contains(file.getId());

          return GestureDetector(
            onLongPress: () => _toggleSelection(file),
            child: Stack(
              children: [
                if (selected)
                  Positioned.fill(
                    child: Container(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color:        Theme.of(context).primaryColor.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(14),
                        border:       Border.all(
                          color: Theme.of(context).primaryColor,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                FileWidget(
                  file:            file,
                  usecaseDataFile: _usecaseFile,
                  onTap: _selectionMode
                      ? () => _toggleSelection(file)
                      : null,
                ),
                if (selected)
                  Positioned(
                    top:   12,
                    right: 46,
                    child: CircleAvatar(
                      radius:          11,
                      backgroundColor: Theme.of(context).primaryColor,
                      child: const Icon(Icons.check,
                          size: 14, color: Colors.white),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ── Lottie vide ──────────────────────────────────────────────
class _EmptyLottie extends StatelessWidget {
  final String message;
  const _EmptyLottie({required this.message});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Lottie.asset(
            'assets/images/lotties/Cloud robotics abstract.json',
            height: 160,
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
        ],
      ),
    ),
  );
}


































// // ============================================================
// // fichiers_sous_groupe_page.dart — SGCP v3
// // Fix : _FakeGroupesEntiter supprimé.
// //   getAllFileForSousGroupe attend GroupesEntiter.getId() == id sous-groupe.
// //   On construit un vrai GroupesEntiter avec id = sousGroupe.id.
// // ============================================================

// import 'package:flutter/material.dart';
// import 'package:file_picker/file_picker.dart';
// import 'package:sgcp/feature/user/Home/files/injection_dependence_file.dart';

// import 'package:sgcp/feature/user/Home/groupe/Application/usecase/usecase_groupe.dart';
// import 'package:sgcp/feature/user/Home/sous%20groupe/Domain/Entite/sous_groupe_entiter.dart';
// import 'package:sgcp/feature/user/Home/files/Application/usecase/usecase_data_file.dart';
// import 'package:sgcp/feature/user/Home/files/Domain/Entite/file_entiter.dart';
// import 'package:sgcp/feature/user/Home/files/Presentation/Widgets/files_widget.dart';
// import 'package:sgcp/feature/user/Home/groupe/Domain/Entite/groupes_entiter.dart';
// // import 'package:sgcp/feature/user/Home/files/Infrastructure/data/injection_usecase_file.dart';

// class FichiersSousGroupePage extends StatefulWidget {
//   final SousGroupeEntiter sousGroupe;
//   final UsecaseGroupe     usecaseGroupe;

//   const FichiersSousGroupePage({
//     super.key,
//     required this.sousGroupe,
//     required this.usecaseGroupe,
//   });

//   @override
//   State<FichiersSousGroupePage> createState() => _FichiersSousGroupePageState();
// }

// class _FichiersSousGroupePageState extends State<FichiersSousGroupePage> {
//   late final UsecaseDataFile _usecaseFile =
//       InjectionUsecaseFile.usecaseDataFile;

//   List<FileEntite> _fichiers = [];
//   bool             _loading  = true;
//   String?          _error;

//   /// Ids des fichiers sélectionnés
//   final Set<int> _selection = {};
//   bool get _selectionMode => _selection.isNotEmpty;

//   @override
//   void initState() {
//     super.initState();
//     _loadFichiers();
//   }

//   // ── Chargement ──────────────────────────────────────────
//   Future<void> _loadFichiers() async {
//     setState(() { _loading = true; _error = null; });
//     try {
//       // On construit un vrai GroupesEntiter dont getId() == id du sous-groupe.
//       // getAllFileForSousGroupe utilise uniquement getId() pour la requête SQL :
//       //   WHERE id_sous_groupe = ?
//       final ge = GroupesEntiter(
//         id:               widget.sousGroupe.id,
//         titre:            widget.sousGroupe.libelle,
//         description:      widget.sousGroupe.description,
//         image:            widget.sousGroupe.image,
//         path:             widget.sousGroupe.folder,
//         numberSousGroupe: 0,
//       );
//       final list = await _usecaseFile.getAllFileForSousGroupe(ge);
//       if (mounted) setState(() { _fichiers = list; _loading = false; });
//     } catch (e) {
//       if (mounted) setState(() { _error = e.toString(); _loading = false; });
//     }
//   }

//   // ── Sélection ───────────────────────────────────────────
//   void _toggleSelection(FileEntite file) {
//     setState(() {
//       if (_selection.contains(file.getId())) {
//         _selection.remove(file.getId());
//       } else {
//         _selection.add(file.getId());
//       }
//     });
//   }

//   void _clearSelection() => setState(() => _selection.clear());

//   // ── Suppression des éléments sélectionnés ───────────────
//   Future<void> _deleteSelected() async {
//     final selected = _fichiers
//         .where((f) => _selection.contains(f.getId()))
//         .toList();

//     final ok = await showDialog<bool>(
//       context: context,
//       builder: (_) => AlertDialog(
//         title:   const Text('Supprimer les fichiers ?'),
//         content: Text('${selected.length} fichier(s) seront supprimés.'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context, false),
//             child: const Text('Annuler'),
//           ),
//           TextButton(
//             onPressed: () => Navigator.pop(context, true),
//             child: const Text('Supprimer',
//                 style: TextStyle(color: Colors.red)),
//           ),
//         ],
//       ),
//     );
//     if (ok != true) return;

//     for (final f in selected) {
//       await _usecaseFile.deleteFile(f);
//     }
//     _clearSelection();
//     await _loadFichiers();
//   }

//   // ── Ajout de fichiers ────────────────────────────────────
//   Future<void> _addFichiers() async {
//     final result = await FilePicker.pickFiles(
//       allowMultiple: true,
//       type:          FileType.any,
//     );
//     if (result == null || result.files.isEmpty) return;

//     final paths = result.files
//         .where((f) => f.path != null)
//         .map((f) => f.path!)
//         .toList();

//     final success = await widget.usecaseGroupe.addFichiersToSousGroupe(
//       idSousGroupe:  widget.sousGroupe.id,
//       fichiersPaths: paths,
//       context:       context,
//     );

//     if (success) await _loadFichiers();
//   }

//   // ════════════════════════════════════════════════════════
//   // BUILD
//   // ════════════════════════════════════════════════════════
//   @override
//   Widget build(BuildContext context) {
//     final theme   = Theme.of(context);
//     final primary = theme.primaryColor;

//     return Scaffold(
//       backgroundColor: const Color(0xFFF4F6F8),
//       appBar: _selectionMode
//           ? _selectionAppBar(primary)
//           : _normalAppBar(primary),
//       body: _buildBody(),
//       floatingActionButton: _selectionMode
//           ? null
//           : FloatingActionButton.extended(
//               onPressed: _addFichiers,
//               icon:      const Icon(Icons.attach_file),
//               label:     const Text('Ajouter des fichiers'),
//             ),
//     );
//   }

//   AppBar _normalAppBar(Color primary) => AppBar(
//     backgroundColor: primary,
//     foregroundColor: Colors.white,
//     title: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Text(
//           'Fichiers',
//           style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//         ),
//         Text(
//           widget.sousGroupe.libelle,
//           style: const TextStyle(fontSize: 11, color: Colors.white70),
//         ),
//       ],
//     ),
//   );

//   AppBar _selectionAppBar(Color primary) => AppBar(
//     backgroundColor: primary,
//     foregroundColor: Colors.white,
//     leading: IconButton(
//       icon:      const Icon(Icons.close),
//       onPressed: _clearSelection,
//     ),
//     title: Text('${_selection.length} sélectionné(s)'),
//     actions: [
//       IconButton(
//         tooltip:   'Supprimer',
//         icon:      const Icon(Icons.delete_outline),
//         onPressed: _deleteSelected,
//       ),
//     ],
//   );

//   Widget _buildBody() {
//     if (_loading) return const Center(child: CircularProgressIndicator());
//     if (_error != null) {
//       return Center(
//         child: Text('Erreur : $_error',
//             style: const TextStyle(color: Colors.red)),
//       );
//     }
//     if (_fichiers.isEmpty) {
//       return _EmptyState(onAdd: _addFichiers);
//     }

//     return RefreshIndicator(
//       onRefresh: _loadFichiers,
//       child: ListView.builder(
//         padding:     const EdgeInsets.symmetric(vertical: 8),
//         itemCount:   _fichiers.length,
//         itemBuilder: (context, index) {
//           final file     = _fichiers[index];
//           final selected = _selection.contains(file.getId());

//           return GestureDetector(
//             // Long press → active le mode sélection
//             onLongPress: () => _toggleSelection(file),
//             child: Stack(
//               children: [
//                 // Fond coloré si sélectionné
//                 if (selected)
//                   Positioned.fill(
//                     child: Container(
//                       margin: const EdgeInsets.symmetric(
//                           horizontal: 12, vertical: 4),
//                       decoration: BoxDecoration(
//                         color: Theme.of(context)
//                             .primaryColor
//                             .withOpacity(0.08),
//                         borderRadius: BorderRadius.circular(14),
//                         border: Border.all(
//                           color: Theme.of(context).primaryColor,
//                           width: 1.5,
//                         ),
//                       ),
//                     ),
//                   ),
//                 FileWidget(
//                   file:            file,
//                   usecaseDataFile: _usecaseFile,
//                   onTap: _selectionMode
//                       ? () => _toggleSelection(file)
//                       : null,
//                 ),
//                 // Coche si sélectionné
//                 if (selected)
//                   Positioned(
//                     top:   12,
//                     right: 46,
//                     child: CircleAvatar(
//                       radius:          11,
//                       backgroundColor: Theme.of(context).primaryColor,
//                       child: const Icon(Icons.check,
//                           size: 14, color: Colors.white),
//                     ),
//                   ),
//               ],
//             ),
//           );
//         },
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
//         Icon(Icons.insert_drive_file_outlined,
//             size: 72, color: Colors.grey.shade300),
//         const SizedBox(height: 12),
//         Text(
//           'Aucun fichier',
//           style: TextStyle(
//             fontSize:   16,
//             color:      Colors.grey.shade500,
//             fontWeight: FontWeight.w500,
//           ),
//         ),
//         const SizedBox(height: 8),
//         TextButton.icon(
//           onPressed: onAdd,
//           icon:  const Icon(Icons.add),
//           label: const Text('Ajouter des fichiers'),
//         ),
//       ],
//     ),
//   );
// }
