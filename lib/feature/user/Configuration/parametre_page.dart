import 'package:flutter/material.dart';
import 'package:sgcp/feature/user/Configuration/Themes/Presentation/pages/config_langue.dart';
import 'package:sgcp/feature/user/Configuration/Themes/Presentation/pages/config_theme.dart';
import 'package:sgcp/feature/user/Configuration/Themes/Presentation/widgets/section_title.dart';
import 'package:sgcp/feature/user/Configuration/Themes/Presentation/widgets/tile.dart';

class ParametrePage extends StatefulWidget {
  const ParametrePage({super.key});

  @override
  State<ParametrePage> createState() => _ParametrePageState();
}

class _ParametrePageState extends State<ParametrePage> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      // backgroundColor: const Color(0xFF0E1621),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 280,
            // backgroundColor: Colors.transparent,
            elevation: 0,
            // leading: ,
            actions: [
              IconButton(
                icon: const Icon(Icons.more_vert, color: Colors.white),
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
                    // IMAGE BACKGROUND
                    Image.asset(
                      'assets/images/default/Etudiant/DefaultUser/Poo.jpeg',
                      fit: BoxFit.cover,
                    ),

                    // OVERLAY sombre
                    Container(
                      color: Colors.black.withOpacity(0.4 * (1 - percent)),
                    ),

                    // CONTENU
                    Positioned(
                      bottom: 20 + (40 * percent),
                      left: 0,
                      right: 0,
                      child: Column(
                        children: [
                          // AVATAR
                          Transform.scale(
                            scale: 0.6 + (0.4 * percent),
                            child: Stack(
                              alignment: Alignment.bottomRight,
                              children: [
                                CircleAvatar(
                                  radius: 50,
                                  backgroundImage: const AssetImage(
                                    'assets/images/default/Etudiant/DefaultUser/Poo.jpeg',
                                  ),
                                ),

                                // BOUTON EDIT (bien positionné)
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

                          // NOM
                          Opacity(
                            opacity: percent,
                            child: const Text(
                              "anderson",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          // STATUS
                          Opacity(
                            opacity: percent,
                            child: const Text("en ligne"),
                          ),
                        ],
                      ),
                    ),

                    // TITRE QUI APPARAÎT EN HAUT AU SCROLL
                    Positioned(
                      left: 60,
                      bottom: 16,
                      child: Opacity(
                        opacity: 1 - percent,
                        child: const Text(
                          "anderson",
                          style: TextStyle(fontSize: 18),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),

          // CONTENU
          SliverList(
            delegate: SliverChildListDelegate([
              SectionTiTle.buildSectionTitle('Informations personnelles',context),
              Tile.buildListTile(
                icon: Icons.person,
                title: 'Nom d’utilisateur',
                onTap: () {},
                subtitle: 'Modifier ses infos de personnel',
                context: context
              ),
              Tile.buildListTile(
                icon: Icons.switch_account,
                title: 'changer de Compte',
                onTap: () {},
                subtitle: 'Se connecter a un autre compte',
                context: context
              ),
              Tile.buildListTile(
                icon:Icons.system_update_alt,
                title: 'Mettre a niveau',
                onTap: () {},
                subtitle: 'Rechercher et mettre a niveau differents unite d\'enseignement ',
                context: context
              ),
              Tile.buildListTile(
                icon: Icons.add_circle_outline_rounded,
                title: 'Ajouter des information',
                onTap: () {},
                subtitle: 'date naissance, genre, bio, lieu de resident',
                context: context
              ),
              SectionTiTle.buildSectionTitle('Theme et apparences', context),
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
                subtitle: 'theme de Couleur, Police et langue',
                context: context
              ),
              Tile.buildListTile(
                icon: Icons.language_rounded,
                title: 'langue',
                onTap:  () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ConfigLangue(),
                    ),
                  );
                },
                subtitle: 'Changer de langue',
                context: context
              ),
              SectionTiTle.buildSectionTitle('Sécurité et vérification', context),
              Tile.buildListTile(
                icon: Icons.policy,
                title: 'politique d\'utilisation  et confidentiallite',
                onTap: () {},
                subtitle: 'passe a revue la politique d\'utilisation et de confidentialite',
                context: context
              ),
              Tile.buildListTile(
                icon: Icons.help,
                title: 'Poser une question',
                onTap: () {},
                subtitle: 'contacter un develloppeur',
                context: context
              ),
              Tile.buildListTile(
                icon: Icons.auto_stories_rounded,
                title: 'Aide et mode d\'emploi',
                onTap: () {},
                subtitle: 'contacter un develloppeur',
                context: context
              ),
              Tile.buildListTile(
                icon: Icons.system_update,
                title: 'Recherche et mises a jours',
                onTap: () {},
                subtitle: 'rechercher des mise a jour de l\'application',
                context: context
              ),
            ]),
          ),
        ],
      ),
    );
  }
}
