import 'dart:io';

import 'package:flutter/material.dart';
import 'package:sgcp/feature/user/Configuration/parametre_page.dart';
import 'package:sgcp/feature/user/Integration/Presentation/Controllers/navigation_integration_flow_controllers.dart';
import 'package:sgcp/feature/user/Search/presentation/pages/searche_page.dart';
import 'package:sgcp/feature/user/user/Domain/entite/academic_account.dart';
import 'package:sgcp/feature/user/user/Domain/entite/user_profile.dart';
import 'package:sgcp/feature/user/user/Infrastructure/data/acadenic_accounts_service.dart';
import 'package:sgcp/feature/user/user/Infrastructure/data/local_storage_service.dart';

class MyDrawer extends StatefulWidget {
  const MyDrawer({super.key});

  @override
  State<MyDrawer> createState() => _MyDrawerState();
}

class _MyDrawerState extends State<MyDrawer> {
  late Future<void> _future;

  List<AcademicAccount> comptesList = [];

  AcademicAccount? activeAccount;

  UserProfile? infosProfil;

  bool showAddAccount = false;

  @override
  void initState() {
    super.initState();
    _future = load();
  }

  Future<void> load() async {

    infosProfil = await LocalStorageService.getUser();

    comptesList = await AcademicAccountsService.loadAccounts();

    activeAccount = await AcademicAccountsService.getActiveAccount();
  }

  Future<void> changeActiveAccount(
    AcademicAccount selected,
  ) async {

    for (var account in comptesList) {
      account.isActive = false;
    }

    selected.isActive = true;

    await AcademicAccountsService
        .saveAccounts(comptesList);

    setState(() {
      activeAccount = selected;
    });
  }

  ImageProvider getProfileImage(
    UserProfile user,
  ) {

    /// IMAGE LOCALE
    if (user.localPhoto != null &&
        user.localPhoto!.isNotEmpty) {

      final file = File(user.localPhoto!);

      if (file.existsSync()) {
        return FileImage(file);
      }
    }

    /// IMAGE FIREBASE
    if (user.onlinePhoto != null &&
        user.onlinePhoto!.isNotEmpty) {

      return NetworkImage(
        user.onlinePhoto!,
      );
    }

    /// IMAGE ASSET
    return const AssetImage(
      'assets/images/default/Etudiant/DefaultUser/Poo.jpeg',
    );
  }

  @override
  Widget build(BuildContext context) {

    final theme = Theme.of(context);

    return Drawer(

      child: FutureBuilder<void>(

        future: _future,

        builder: (context, snapshot) {

          /// LOADING
          if (snapshot.connectionState ==
              ConnectionState.waiting) {

            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          /// ERREUR
          if (snapshot.hasError) {

            return Center(
              child: Text(
                "Erreur : ${snapshot.error}",
              ),
            );
          }

          /// PAS DE PROFIL
          if (infosProfil == null) {

            return const Center(
              child: Text(
                "Utilisateur introuvable",
              ),
            );
          }

          return ListView(

            padding: EdgeInsets.zero,

            children: [

              /// =========================
              /// HEADER
              /// =========================
              SizedBox(

                height: 290,

                child: DrawerHeader(

                  decoration: BoxDecoration(
                    color: theme.primaryColor,
                  ),

                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),

                  child: Column(

                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [

                      /// =========================
                      /// USER INFOS
                      /// =========================
                      Row(

                        crossAxisAlignment:
                            CrossAxisAlignment.start,

                        children: [

                          /// PHOTO
                          Container(

                            width: 65,
                            height: 65,

                            decoration: BoxDecoration(

                              borderRadius:
                                  BorderRadius.circular(
                                14,
                              ),

                              image: DecorationImage(
                                image: getProfileImage(
                                  infosProfil!,
                                ),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),

                          const SizedBox(width: 12),

                          /// NOM + EMAIL
                          Expanded(

                            child: Column(

                              crossAxisAlignment:
                                  CrossAxisAlignment
                                      .start,

                              children: [

                                Text(

                                  '${infosProfil!.nomUser} ${infosProfil!.prenomUser}',

                                  maxLines: 1,

                                  overflow:
                                      TextOverflow
                                          .ellipsis,

                                  style: theme
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                    color:
                                        Colors.white,
                                    fontWeight:
                                        FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 4),

                                Text(

                                  infosProfil!.email,

                                  maxLines: 1,

                                  overflow:
                                      TextOverflow
                                          .ellipsis,

                                  style: theme
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                    color:
                                        Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 22),

                      /// =========================
                      /// ACTIVE ACCOUNT
                      /// =========================
                      if (activeAccount != null)

                        Column(

                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,

                          children: [

                            Text(

                              activeAccount!
                                  .academicPath
                                  .universiteNom,

                              maxLines: 1,

                              overflow:
                                  TextOverflow
                                      .ellipsis,

                              style: theme
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 4),

                            Text(

                              activeAccount!
                                  .academicPath
                                  .faculteNom,

                              maxLines: 1,

                              overflow:
                                  TextOverflow
                                      .ellipsis,

                              style: theme
                                  .textTheme
                                  .bodySmall,
                            ),

                            const SizedBox(height: 4),

                            Text(

                              '${activeAccount!.academicPath.filiereNom} - ${activeAccount!.academicPath.niveauNom}',

                              maxLines: 1,

                              overflow:
                                  TextOverflow
                                      .ellipsis,

                              style: theme
                                  .textTheme
                                  .bodySmall,
                            ),
                          ],
                        ),

                      /// =========================
                      /// NO ACCOUNT
                      /// =========================
                      if (activeAccount == null)

                        Container(

                          padding:
                              const EdgeInsets.all(12),

                          decoration: BoxDecoration(

                            color: Colors.white12,

                            borderRadius:
                                BorderRadius.circular(
                              12,
                            ),
                          ),

                          child: const Text(
                            "Aucun parcours académique configuré",
                          ),
                        ),

                      const SizedBox(height: 14),

                      /// =========================
                      /// TITRE COMPTES
                      /// =========================
                      Row(

                        mainAxisAlignment:
                            MainAxisAlignment
                                .spaceBetween,

                        children: [

                          Text(

                            "Comptes Universitaires",

                            style: theme
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),

                          IconButton(

                            icon: Icon(

                              showAddAccount
                                  ? Icons
                                      .keyboard_arrow_up
                                  : Icons
                                      .keyboard_arrow_down,
                            ),

                            onPressed: () {

                              setState(() {
                                showAddAccount =
                                    !showAddAccount;
                              });
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              /// =========================
              /// LISTE DES COMPTES
              /// =========================
              if (showAddAccount)

                ...comptesList.map(

                  (compte) => CheckboxListTile(

                    value: compte.isActive,

                    secondary: CircleAvatar(
                      backgroundImage:
                          getProfileImage(
                        infosProfil!,
                      ),
                    ),

                    title: Text(

                      '${compte.academicPath.filiereNom} - ${compte.academicPath.niveauNom}',

                      maxLines: 2,

                      overflow:
                          TextOverflow.ellipsis,

                      style: theme
                          .textTheme
                          .titleMedium
                          ?.copyWith(
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    subtitle: Text(

                      compte
                          .academicPath
                          .faculteNom,

                      maxLines: 2,

                      overflow:
                          TextOverflow.ellipsis,
                    ),

                    onChanged: (_) async {

                      await changeActiveAccount(
                        compte,
                      );
                    },
                  ),
                ),

              /// =========================
              /// AJOUTER COMPTE
              /// =========================
              if (showAddAccount)

                ListTile(

                  leading:
                      const Icon(Icons.add),

                  title: const Text(
                    "Ajouter un compte",
                  ),

                  onTap: () {

                    /// TODO
                  },
                ),

              const Divider(),

              /// =========================
              /// MENU
              /// =========================
              ...[
                {
                  'icon': Icons.home,
                  'text': 'Accueil',
                  'index': 0,
                },
                {
                  'icon': Icons.inventory,
                  'text': 'Groupes',
                  'index': 2,
                },
                {
                  'icon': Icons.history,
                  'text': 'Recent',
                  'index': 3,
                },
                {
                  'icon': Icons.favorite,
                  'text': 'Favoris',
                  'index': 4,
                },
              ].map(

                (item) => ListTile(

                  leading: Icon(
                    item['icon'] as IconData,
                  ),

                  title: Text(
                    item['text'] as String,
                  ),

                  onTap: () {

                    Navigator.push(

                      context,

                      PageRouteBuilder(

                        pageBuilder:
                            (_, __, ___) =>
                                NavigationIntegrationFlowControllers.finish(
                          selectedIndex:
                              item['index']
                                  as int,
                        ),
                      ),
                    );
                  },
                ),
              ),

              /// =========================
              /// SEARCH
              /// =========================
              ListTile(

                leading:
                    const Icon(Icons.search),

                title: const Text(
                  "Rechercher",
                ),

                onTap: () {

                  Navigator.push(

                    context,

                    MaterialPageRoute(
                      builder:
                          (_) => SearchPage(),
                    ),
                  );
                },
              ),

              /// =========================
              /// MESSAGERIE
              /// =========================
              ListTile(

                leading:
                    const Icon(Icons.message),

                title: const Text(
                  "Messagerie",
                ),

                onTap: () {

                  Navigator.push(

                    context,

                    MaterialPageRoute(
                      builder:
                          (_) => SearchPage(),
                    ),
                  );
                },
              ),

              /// =========================
              /// BIBLIOTHEQUE
              /// =========================
              ListTile(

                leading:
                    const Icon(Icons.book),

                title: const Text(
                  "Bibliothèque",
                ),

                onTap: () {

                },
              ),

              /// =========================
              /// PARAMETRES
              /// =========================
              ListTile(

                leading:
                    const Icon(Icons.settings),

                title: const Text(
                  "Paramètres",
                ),

                onTap: () {

                  Navigator.push(

                    context,

                    MaterialPageRoute(
                      builder:
                          (_) => ParametrePage(),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}