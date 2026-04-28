import 'package:flutter/material.dart';
import 'package:sgcp/feature/user/Configuration/Themes/Presentation/pages/config_theme.dart';

class ParametrePage extends StatefulWidget {
  const ParametrePage({super.key});

  @override
  State<ParametrePage> createState() => _ParametrePageState();
}

class _ParametrePageState extends State<ParametrePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E1621),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 280,
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: const BackButton(color: Colors.white),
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
                      "assets/images/default_user.png",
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
                                    "assets/images/default_user.png",
                                  ),
                                ),

                                // BOUTON EDIT (bien positionné)
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.blue,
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
                            child: const Text(
                              "en ligne",
                              style: TextStyle(color: Colors.white70),
                            ),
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
                          style: TextStyle(color: Colors.white, fontSize: 18),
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
              _sectionDivider(),
              _tile(Icons.person, "Nom d'utilisateur", "anderson"),
              _tile(Icons.phone, "+237 6 40 02 81 64", "Téléphone"),
              _tile(Icons.info, "Aucune", "Bio"),
              _sectionDivider(),
              _tile(Icons.person, "Nom d'utilisateur", "anderson"),
              _tile(Icons.phone, "+237 6 40 02 81 64", "Téléphone"),
              _tile(Icons.info, "Aucune", "Bio"),
              _sectionDivider(),
              _tile(Icons.person, "Nom d'utilisateur", "anderson"),
              _tile(Icons.phone, "+237 6 40 02 81 64", "Téléphone"),
              _tile(Icons.info, "Aucune", "Bio"),
              _sectionDivider(),
              _tile(Icons.person, "Nom d'utilisateur", "anderson"),
              _tile(Icons.phone, "+237 6 40 02 81 64", "Téléphone"),
              _tile(Icons.info, "Aucune", "Bio"),
              _sectionDivider(),
              _tile(
                Icons.warning,
                "Numéro toujours valide ?",
                "Vérifiez votre numéro",
              ),
              _tile(Icons.cake, "Ajoutez votre anniversaire", ""),
              _tile(
                Icons.devices,
                "Appareils",
                "Connecté sur plusieurs appareils",
              ),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _sectionDivider() {
    return Container(
      height: 12,
      color: const Color(0xFF0B141A), // fond plus foncé (interligne)
    );
  }

  Widget _tile(IconData icon, String title, String subtitle) {
    return Container(
      color: const Color(0xFF17212B),
      child: ListTile(
        leading: Icon(icon, color: Colors.white70),
        title: Text(title, style: const TextStyle(color: Colors.white)),
        subtitle: subtitle.isNotEmpty
            ? Text(subtitle, style: const TextStyle(color: Colors.white54))
            : null,
        onTap: () {
          Navigator.push(
            context,
            PageRouteBuilder(pageBuilder: (_, __, ___) => AppearancePage()),
          );
        },
      ),
    );
  }

  // @override
  // Widget build(BuildContext context) {
  //   return Scaffold(
  //     body: CustomScrollView(
  //       slivers: [
  //         SliverAppBar(
  //           pinned: true,
  //           expandedHeight: 200,
  //           backgroundColor: Colors.redAccent,
  //           flexibleSpace: FlexibleSpaceBar(
  //             title: const Text('anderson'),
  //             background: Stack(
  //               children: [
  //                 Container(color: Colors.redAccent),
  //                 Positioned(
  //                   bottom: 16,
  //                   left: 16,
  //                   child: Row(
  //                     children: [
  //                       CircleAvatar(
  //                         radius: 40,
  //                         backgroundImage: AssetImage(
  //                           'assets/images/IMG-20260425-WA0026.jpg',
  //                         ),
  //                       ),
  //                       const SizedBox(width: 16),
  //                       IconButton(
  //                         onPressed: () {
  //                           // Action éditer
  //                         },
  //                         icon: const Icon(Icons.edit, color: Colors.white),
  //                       ),
  //                     ],
  //                   ),
  //                 ),
  //               ],
  //             ),
  //           ),
  //           actions: [
  //             IconButton(
  //               icon: const Icon(Icons.more_vert),
  //               onPressed: () {
  //                 // Menu trois points
  //               },
  //             ),
  //           ],
  //         ),
  //         SliverList(
  //           delegate: SliverChildListDelegate([
  //             _buildSectionTitle('Informations personnelles'),
  //             _buildListTile(
  //               icon: Icons.person,
  //               title: 'Nom d’utilisateur',
  //               onTap: () {},
  //               subtitle: 'Modifier ses infos de personnel',
  //             ),
  //             _buildListTile(
  //               icon: Icons.person,
  //               title: 'changer de Compte',
  //               onTap: () {},
  //               subtitle: 'Se connecter a un autre et trouver d\'autre contenu',
  //             ),
  //             _buildListTile(
  //               icon: Icons.phone,
  //               title: 'Téléphone',
  //               onTap: () {},
  //               subtitle: '+237 6 40 02 81 64',
  //             ),
  //             _buildListTile(
  //               icon: Icons.info_outline,
  //               title: 'Bio',
  //               onTap: () {},
  //               subtitle: 'Aucune',
  //             ),
  //             _buildSectionTitle('Theme et apparences'),
  //             _buildListTile(
  //               icon: Icons.palette_sharp,
  //               title: 'Apparence',
  //               onTap: () {
  //                 Navigator.push(
  //                   context,
  //                   PageRouteBuilder(
  //                     pageBuilder: (_, __, ___) => AppearancePage(),
  //                   ),
  //                 );
  //               },
  //               subtitle: 'theme de Couleur, Police et langue',
  //             ),
  //             _buildListTile(
  //               icon: Icons.language_rounded,
  //               title: 'langue',
  //               onTap: () {},
  //               subtitle: 'Changer de langue',
  //             ),
  //             _buildSectionTitle('Sécurité et vérification'),
  //             _buildListTile(
  //               icon: Icons.warning_amber_outlined,
  //               title: 'Numéro de téléphone',
  //               onTap: () {},
  //               subtitle: '+237 6 40 02 81 64 est toujours votre numéro ?',
  //             ),
  //             _buildListTile(
  //               icon: Icons.cake,
  //               title: 'Anniversaire',
  //               onTap: () {},
  //               subtitle: 'Ajoutez votre anniversaire',
  //             ),
  //             _buildListTile(
  //               icon: Icons.devices,
  //               title: 'Appareils',
  //               onTap: () {},
  //               subtitle: 'Vous êtes également connecté sur 15U780-...',
  //             ),
  //           ]),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // Widget _buildSectionTitle(String title) {
  //   return Container(
  //     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  //     color: Colors.grey.shade800,
  //     child: Text(
  //       title,
  //       style: const TextStyle(
  //         color: Colors.white70,
  //         fontWeight: FontWeight.bold,
  //       ),
  //     ),
  //   );
  // }

  // Widget _buildListTile({
  //   required IconData icon,
  //   required String title,
  //   required String subtitle,
  //   required Function() onTap,
  // }) {
  //   return Container(
  //     color: Colors.grey.shade900,
  //     child: ListTile(
  //       leading: Icon(icon, color: Colors.white70),
  //       title: Text(title, style: const TextStyle(color: Colors.white)),
  //       subtitle: Text(subtitle, style: const TextStyle(color: Colors.white54)),
  //       onTap: onTap,
  //     ),
  //   );
  // }
}
