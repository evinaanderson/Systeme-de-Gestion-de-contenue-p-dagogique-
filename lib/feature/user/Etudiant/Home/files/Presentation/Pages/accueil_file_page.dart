import 'package:flutter/material.dart';
import 'package:sgcp/feature/user/Etudiant/Core/Domaine/Entite/floating_boutons_Item_entiter.dart';
import 'package:sgcp/feature/user/Etudiant/Core/Presentation/Widgets/Appbar/AppBar.dart';
import 'package:sgcp/feature/user/Etudiant/Core/Presentation/Widgets/Body/body_widget.dart';
import 'package:sgcp/feature/user/Etudiant/Core/Presentation/Widgets/Boutons/my_floationg_buttons_ue.dart';
import 'package:sgcp/feature/user/Etudiant/Core/Presentation/Widgets/Drawer/drawer.dart';
import 'package:sgcp/feature/user/Etudiant/Home/files/Application/usecase/usecase_data_file.dart';
import 'package:sgcp/feature/user/Etudiant/Home/files/Domain/Entite/file_entiter.dart';
import 'package:sgcp/feature/user/Etudiant/Home/files/Presentation/Widgets/files_widget.dart';
import 'package:sgcp/feature/user/Etudiant/Home/ue/Application/usecase/usecase_ue.dart';

// import 'package:synergie_tech_doc/Features/User/Home/ues/session/domain/entities/file_entiter.dart';

//les widget
// import 'package:synergie_tech_doc/Features/User/Core/Presentation/Widgets/Animate.dart';
// import 'package:synergie_tech_doc/Features/User/Core/Presentation/Widgets/appbar/AppBar.dart';
// import 'package:synergie_tech_doc/features/User/Core/Presentation/Widgets/body.dart';
// import 'package:systeme_de_gestion_des_contenus_pedagogiques/feature/user/Home/Core/Domaine/Entite/floating_boutons_Item_entiter.dart';
// import 'package:systeme_de_gestion_des_contenus_pedagogiques/feature/user/Home/Core/Presentation/Widgets/Appbar/AppBar.dart';
// import 'package:systeme_de_gestion_des_contenus_pedagogiques/feature/user/Home/Core/Presentation/Widgets/Body/body_widget.dart';
// import 'package:systeme_de_gestion_des_contenus_pedagogiques/feature/user/Home/Core/Presentation/Widgets/Boutons/my_floationg_buttons_ue.dart';
// import 'package:systeme_de_gestion_des_contenus_pedagogiques/feature/user/Home/Core/Presentation/Widgets/Drawer/drawer.dart';
// import 'package:systeme_de_gestion_des_contenus_pedagogiques/feature/user/Home/files/Application/usecase/usecase_data_file.dart';
// import 'package:systeme_de_gestion_des_contenus_pedagogiques/feature/user/Home/files/Domain/Entite/file_entiter.dart';
// import 'package:systeme_de_gestion_des_contenus_pedagogiques/feature/user/Home/files/Presentation/Widgets/files_widget.dart';
// import 'package:systeme_de_gestion_des_contenus_pedagogiques/feature/user/Home/ues/ue/Application/usecase/usecase_ue.dart';
// import '../../../../Core/Presentation/Widgets/drawer/drawer.dart';

class FilePage extends StatefulWidget {
  final List<FileEntite> listPdf;
  final List<FileEntite> listAudio;
  final List<FileEntite> listVideo;
  final List<FileEntite> listArchive;
  final List<FileEntite> listImage;
  final List<FileEntite> listAutre;
  final UsecaseDataFile dataFile;
  final UsecaseUe usecaseUe;
  final List<FloatingBoutonsItemEntiter> items;
  const FilePage({
    super.key,
    required this.dataFile,
    required this.items,
    required this.usecaseUe,
    required this.listArchive,
    required this.listAudio,
    required this.listAutre,
    required this.listImage,
    required this.listPdf,
    required this.listVideo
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
      drawer: FutureBuilder(
        future: Future.wait([
          widget.usecaseUe.getInfosProfile(),
          widget.usecaseUe.getInfosCompte(),
          widget.usecaseUe.getAllCompte(),
        ]),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Drawer(
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final data = snapshot.data as List;
          return MyDrawer.hamburger(context, data[0], data[1], data[2]);
        },
      ),
      appBar: MyAppBar(
        selectedIndex: selectedIndex,
        onTabChanged: (i) => setState(() => selectedIndex = i),
        labels: labels,
        icons: icons,
      ),
      body: getBodyWidget(selectedIndex),
      floatingActionButton: MyFloatingButtonsUe(
        isOpen: isOpen,
        items: widget.items,
        onMainPressed: () {
          setState(() => isOpen = !isOpen);
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget getBodyWidget(int index) {
    switch (index) {
      case 0:
        return BodyWidget.listWidget<FileEntite>(
          items: widget.listPdf,
          builder: (context, file) {
            return FileWidget(
              file: file,
              usecaseDataFile: widget.dataFile,
              onTap: () {},
            );
          },
        );
      // return Body1.file(filesPdf, (id) {
      //   setState(() {
      //     filesPdf.removeWhere((element) => element.getId() == id);
      //   });
      // });

      case 1:
        return BodyWidget.listWidget<FileEntite>(
          items: widget.listImage,
          builder: (context, file) {
            return FileWidget(
              file: file,
              usecaseDataFile: widget.dataFile,
              onTap: () {},
            );
          },
        );
      // return Body1.file(filesImage, (id) {
      //   setState(() {
      //     filesImage.removeWhere((element) => element.getId() == id);
      //   });
      // });

      case 2:
        return BodyWidget.listWidget<FileEntite>(
          items: widget.listAudio,
          builder: (context, file) {
            return FileWidget(
              file: file,
              usecaseDataFile: widget.dataFile,
              onTap: () {},
            );
          },
        );
      // return Body1.file(filesAudio, (id) {
      //   setState(() {
      //     filesAudio.removeWhere((element) => element.getId() == id);
      //   });
      // });

      case 3:
        return BodyWidget.listWidget<FileEntite>(
          items: widget.listVideo,
          builder: (context, file) {
            return FileWidget(
              file: file,
              usecaseDataFile: widget.dataFile,
              onTap: () {},
            );
          },
        );
      // return Body1.file(filesVideos, (id) {
      //   setState(() {
      //     filesVideos.removeWhere((element) => element.getId() == id);
      //   });
      // });

      case 4:
        return BodyWidget.listWidget<FileEntite>(
          items: widget.listArchive,
          builder: (context, file) {
            return FileWidget(
              file: file,
              usecaseDataFile: widget.dataFile,
              onTap: () {},
            );
          },
        );
      // return Body1.file(filesArchives, (id) {
      //   setState(() {
      //     filesArchives.removeWhere((element) => element.getId() == id);
      //   });
      // });

      case 5:
        return BodyWidget.listWidget<FileEntite>(
          items:widget.listAutre,
          builder: (context, file) {
            return FileWidget(
              file: file,
              usecaseDataFile: widget.dataFile,
              onTap: () {},
            );
          },
        );
      // return Body1.file(filesAutres, (id) {
      //   setState(() {
      //     filesAutres.removeWhere((element) => element.getId() == id);
      //   });
      // });

      default:
        return const Center(child: Text('Mes Pdf'));
    }
  }
}
