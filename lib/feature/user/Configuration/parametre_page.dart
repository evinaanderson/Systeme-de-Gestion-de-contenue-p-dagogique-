import 'dart:io';

import 'package:flutter/material.dart';
import 'package:sgcp/feature/user/Configuration/Themes/Presentation/pages/config_langue.dart';
import 'package:sgcp/feature/user/Configuration/Themes/Presentation/pages/config_theme.dart';
import 'package:sgcp/feature/user/Configuration/Themes/Presentation/widgets/section_title.dart';
import 'package:sgcp/feature/user/Configuration/Themes/Presentation/widgets/tile.dart';
import 'package:sgcp/feature/user/user/Domain/entite/user_profile.dart';
import 'package:sgcp/feature/user/user/Infrastructure/data/local_storage_service.dart';

class ParametrePage extends StatefulWidget {
  const ParametrePage({super.key});

  @override
  State<ParametrePage> createState() => _ParametrePageState();
}

class _ParametrePageState extends State<ParametrePage> {

  UserProfile? user;

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<void> loadUser() async {

    user = await LocalStorageService.getUser();

    setState(() {
      isLoading = false;
    });
  }

  // =========================================================
  // IMAGE UTILISATEUR
  // =========================================================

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

    // =========================================================
    // LOADING
    // =========================================================

    if (isLoading) {

      return const Scaffold(

        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    // =========================================================
    // UTILISATEUR INTROUVABLE
    // =========================================================

    if (user == null) {

      return const Scaffold(

        body: Center(
          child: Text(
            "Utilisateur introuvable",
          ),
        ),
      );
    }

    return Scaffold(

      body: CustomScrollView(

        slivers: [

          // =========================================================
          // APPBAR
          // =========================================================

          SliverAppBar(

            pinned: true,

            expandedHeight: 280,

            elevation: 0,

            actions: [

              IconButton(

                icon: const Icon(
                  Icons.more_vert,
                  color: Colors.white,
                ),

                onPressed: () {},
              ),
            ],

            flexibleSpace: LayoutBuilder(

              builder: (context, constraints) {

                double percent =
                    (constraints.maxHeight - kToolbarHeight) /
                    (280 - kToolbarHeight);

                percent = percent.clamp(0.0, 1.0);

                return Stack(

                  fit: StackFit.expand,

                  children: [

                    // =========================================================
                    // IMAGE BACKGROUND
                    // =========================================================

                    Image(

                      image: getProfileImage(user!),

                      fit: BoxFit.cover,
                    ),

                    // =========================================================
                    // OVERLAY
                    // =========================================================

                    Container(
                      color: Colors.black.withOpacity(
                        0.4 * (1 - percent),
                      ),
                    ),

                    // =========================================================
                    // CONTENU PRINCIPAL
                    // =========================================================

                    Positioned(

                      bottom: 20 + (40 * percent),

                      left: 0,

                      right: 0,

                      child: Column(

                        children: [

                          // =========================================================
                          // AVATAR
                          // =========================================================

                          Transform.scale(

                            scale: 0.6 + (0.4 * percent),

                            child: Stack(

                              alignment: Alignment.bottomRight,

                              children: [

                                CircleAvatar(

                                  radius: 50,

                                  backgroundImage:
                                      getProfileImage(user!),
                                ),

                                // =========================================================
                                // EDIT BUTTON
                                // =========================================================

                                Positioned(

                                  bottom: 0,

                                  right: 0,

                                  child: Container(

                                    decoration: BoxDecoration(

                                      shape: BoxShape.circle,

                                      color: theme.colorScheme.secondary,
                                    ),

                                    child: IconButton(

                                      icon: const Icon(

                                        Icons.edit,

                                        color: Colors.white,

                                        size: 18,
                                      ),

                                      onPressed: () {},
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 10),

                          // =========================================================
                          // NOM
                          // =========================================================

                          Opacity(

                            opacity: percent,

                            child: Text(

                              "${user!.nomUser} ${user!.prenomUser}",

                              textAlign: TextAlign.center,

                              style: const TextStyle(

                                color: Colors.white,

                                fontSize: 22,

                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          // =========================================================
                          // STATUS
                          // =========================================================

                          Opacity(

                            opacity: percent,

                            child: Text(

                              user!.email,

                              style: const TextStyle(
                                color: Colors.white70,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // =========================================================
                    // TITRE COLLAPSÉ
                    // =========================================================

                    Positioned(

                      left: 60,

                      bottom: 16,

                      child: Opacity(

                        opacity: 1 - percent,

                        child: Text(

                          "${user!.nomUser} ${user!.prenomUser}",

                          style: const TextStyle(
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),

          // =========================================================
          // CONTENU
          // =========================================================

          SliverList(

            delegate: SliverChildListDelegate([

              // =========================================================
              // INFORMATIONS PERSONNELLES
              // =========================================================

              SectionTiTle.buildSectionTitle(
                'Informations personnelles',
                context,
              ),

              Tile.buildListTile(

                icon: Icons.person,

                title: 'Nom d’utilisateur',

                onTap: () {},

                subtitle: 'Modifier ses infos de personnel',

                context: context,
              ),

              Tile.buildListTile(

                icon: Icons.switch_account,

                title: 'changer de Compte',

                onTap: () {},

                subtitle: 'Se connecter a un autre compte',

                context: context,
              ),

              Tile.buildListTile(

                icon: Icons.system_update_alt,

                title: 'Mettre a niveau',

                onTap: () {},

                subtitle:
                    'Rechercher et mettre a niveau differents unite d\'enseignement ',

                context: context,
              ),

              Tile.buildListTile(

                icon: Icons.add_circle_outline_rounded,

                title: 'Ajouter des information',

                onTap: () {},

                subtitle:
                    'date naissance, genre, bio, lieu de resident',

                context: context,
              ),

              // =========================================================
              // THEME
              // =========================================================

              SectionTiTle.buildSectionTitle(
                'Theme et apparences',
                context,
              ),

              Tile.buildListTile(

                icon: Icons.palette_sharp,

                title: 'Apparence',

                onTap: () {

                  Navigator.push(

                    context,

                    MaterialPageRoute(
                      builder: (_) => AppearancePage(),
                    ),
                  );
                },

                subtitle:
                    'theme de Couleur, Police et langue',

                context: context,
              ),

              Tile.buildListTile(

                icon: Icons.language_rounded,

                title: 'langue',

                onTap: () {

                  Navigator.push(

                    context,

                    MaterialPageRoute(
                      builder: (_) => ConfigLangue(),
                    ),
                  );
                },

                subtitle: 'Changer de langue',

                context: context,
              ),

              // =========================================================
              // SECURITE
              // =========================================================

              SectionTiTle.buildSectionTitle(
                'Sécurité et vérification',
                context,
              ),

              Tile.buildListTile(

                icon: Icons.policy,

                title:
                    'politique d\'utilisation  et confidentiallite',

                onTap: () {},

                subtitle:
                    'passe a revue la politique d\'utilisation et de confidentialite',

                context: context,
              ),

              Tile.buildListTile(

                icon: Icons.help,

                title: 'Poser une question',

                onTap: () {},

                subtitle: 'contacter un develloppeur',

                context: context,
              ),

              Tile.buildListTile(

                icon: Icons.auto_stories_rounded,

                title: 'Aide et mode d\'emploi',

                onTap: () {},

                subtitle: 'contacter un develloppeur',

                context: context,
              ),

              Tile.buildListTile(

                icon: Icons.system_update,

                title: 'Recherche et mises a jours',

                onTap: () {},

                subtitle:
                    'rechercher des mise a jour de l\'application',

                context: context,
              ),

              const SizedBox(height: 30),
            ]),
          ),
        ],
      ),
    );
  }
}