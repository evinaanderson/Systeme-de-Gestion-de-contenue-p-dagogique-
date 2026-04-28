import 'package:flutter/material.dart';
import 'package:sgcp/feature/user/Etudiant/Core/Domaine/Entite/floating_boutons_Item_entiter.dart';
import 'package:sgcp/feature/user/Etudiant/Core/Presentation/Widgets/Appbar/AppBar.dart';
import 'package:sgcp/feature/user/Etudiant/Core/Presentation/Widgets/Body/body_widget.dart';
import 'package:sgcp/feature/user/Etudiant/Core/Presentation/Widgets/Boutons/my_floationg_buttons_ue.dart';
import 'package:sgcp/feature/user/Etudiant/Core/Presentation/Widgets/Drawer/drawer.dart';
import 'package:sgcp/feature/user/Etudiant/Home/files/Application/usecase/usecase_data_file.dart';
import 'package:sgcp/feature/user/Etudiant/Home/files/Domain/Entite/file_entiter.dart';
import 'package:sgcp/feature/user/Etudiant/Home/files/Presentation/Widgets/files_widget.dart';
import 'package:sgcp/feature/user/Etudiant/Home/groupe/Domain/Entite/groupes_entiter.dart';
import 'package:sgcp/feature/user/Etudiant/Home/ue/Application/usecase/usecase_ue.dart';

class FilePage extends StatefulWidget {
  bool isGroupe;
  int selectedIndex;
  GroupesEntiter ge;
  final UsecaseUe usecaseUe;
  final UsecaseDataFile usecaseDataFile;
  // final List<FloatingBoutonsItemEntiter> items;
  // final List<FileEntite> listAudio;
  // final List<FileEntite> listVideo;
  // final List<FileEntite> listArchive;
  // final List<FileEntite> listImage;
  // final List<FileEntite> listAutre;
  // final UsecaseDataFile dataFile;
  FilePage({
    super.key,
    required this.usecaseUe,
    required this.ge,
    required this.usecaseDataFile,
    this.isGroupe = false,
    this.selectedIndex = 0,
    // required this.items,
    // required this.dataFile,
    // required this.listArchive,
    // required this.listAudio,
    // required this.listAutre,
    // required this.listImage,
    // required this.listPdf,
    // required this.listVideo
  });

  @override
  State<FilePage> createState() => _FilePageState();
}

class _FilePageState extends State<FilePage> {
  bool isOpen = false;
  int selectedIndex = 0;

  final List<String> labels = [
    'Pdf',
    'Images',
    'Audio',
    'Video',
    'Compresser',
    'Autres',
  ];

  final List<IconData> icons = [
    Icons.bookmark,
    Icons.image,
    Icons.headphones,
    Icons.movie,
    Icons.archive_outlined,
    Icons.folder,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer:MyDrawer.hamburger(context),
      // FutureBuilder(
      //   future: Future.wait([
      //     widget.usecaseUe.getInfosProfile(),
      //     widget.usecaseUe.getInfosCompte(),
      //     widget.usecaseUe.getAllCompte(),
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
      appBar: MyAppBar(
        selectedIndex: widget.selectedIndex,
        onTabChanged: (i) => setState(() => widget.selectedIndex = i),
        labels: labels,
        icons: icons,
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
      floatingActionButton: widget.isGroupe
          ? MyFloatingButtonsUe(
              isOpen: isOpen,
              items: [
                FloatingBoutonsItemEntiter(
                  icon: Icons.bookmark,
                  label: 'Pdf',
                  onPressed: (context) {},
                ),
                FloatingBoutonsItemEntiter(
                  icon: Icons.image,
                  label: 'Images',
                  onPressed: (context) {},
                ),
                FloatingBoutonsItemEntiter(
                  icon: Icons.headphones,
                  label: 'Audio',
                  onPressed: (context) {},
                ),
                FloatingBoutonsItemEntiter(
                  icon: Icons.movie,
                  label: 'Video',
                  onPressed: (context) {},
                ),
                FloatingBoutonsItemEntiter(
                  icon: Icons.archive_outlined,
                  label: 'Compresser',
                  onPressed: (context) {},
                ),
                FloatingBoutonsItemEntiter(
                  icon: Icons.folder,
                  label: 'Autres',
                  onPressed: (context) {},
                ),
              ],
              onMainPressed: () {
                setState(() => isOpen = !isOpen);
              },
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Future<Widget> getBodyWidget(int index) async {
    switch (index) {
      case 0:
        final files = await widget.usecaseDataFile.getAllFileForSousGroupe(
          widget.ge,
        );
        return BodyWidget.listWidget<FileEntite>(
          items: widget.usecaseDataFile.filterFilesByType(files, 'document'),
          builder: (context, file) {
            return FileWidget(
              file: file,
              usecaseDataFile: widget.usecaseDataFile,
              onTap: () {},
            );
          },
        );
      case 1:
        final files = await widget.usecaseDataFile.getAllFileForSousGroupe(
          widget.ge,
        );
        return BodyWidget.listWidget<FileEntite>(
          items: widget.usecaseDataFile.filterFilesByType(files, 'image'),
          builder: (context, file) {
            print("file; ${file.getTitre()}");
            return FileWidget(
              file: file,
              usecaseDataFile: widget.usecaseDataFile,
              onTap: () {},
            );
          },
        );

      case 2:
        final files = await widget.usecaseDataFile.getAllFileForSousGroupe(
          widget.ge,
        );
        return BodyWidget.listWidget<FileEntite>(
          items: widget.usecaseDataFile.filterFilesByType(files, 'audio'),
          builder: (context, file) {
            return FileWidget(
              file: file,
              usecaseDataFile: widget.usecaseDataFile,
              onTap: () {},
            );
          },
        );

      case 3:
        final files = await widget.usecaseDataFile.getAllFileForSousGroupe(
          widget.ge,
        );
        return BodyWidget.listWidget<FileEntite>(
          items: widget.usecaseDataFile.filterFilesByType(files, 'video'),
          builder: (context, file) {
            return FileWidget(
              file: file,
              usecaseDataFile: widget.usecaseDataFile,
              onTap: () {},
            );
          },
        );

      case 4:
        final files = await widget.usecaseDataFile.getAllFileForSousGroupe(
          widget.ge,
        );
        return BodyWidget.listWidget<FileEntite>(
          items: widget.usecaseDataFile.filterFilesByType(files, 'archive'),
          builder: (context, file) {
            return FileWidget(
              file: file,
              usecaseDataFile: widget.usecaseDataFile,
              onTap: () {},
            );
          },
        );

      case 5:
        final files = await widget.usecaseDataFile.getAllFileForSousGroupe(
          widget.ge,
        );
        return BodyWidget.listWidget<FileEntite>(
          items: widget.usecaseDataFile.filterFilesByType(files, 'autre'),
          builder: (context, file) {
            return FileWidget(
              file: file,
              usecaseDataFile: widget.usecaseDataFile,
              onTap: () {},
            );
          },
        );

      default:
        return const Center(child: Text('Mes Pdf'));
    }
  }
}
