import 'package:flutter/material.dart';
import 'package:sgcp/feature/user/Configuration/parametre_page.dart';
import 'package:sgcp/feature/user/Search/presentation/pages/searche_page.dart';
import 'package:sgcp/feature/user/user/Application/usecase_user.dart';
import 'package:sgcp/feature/user/Etudiant/Domaine/entiter/etudiant.dart';
import 'package:sgcp/feature/user/user/Domain/entite/user_profile.dart';
import 'package:sgcp/feature/user/user/Controllers/injection_user_usercase.dart';
import 'package:sgcp/feature/user/Integration/Presentation/Controllers/navigation_integration_flow_controllers.dart';

class MyDrawer {
  static Drawer hamburger(BuildContext context) {
    InjectionUsecaseUser.init();
    UsecaseUser usecaseUser = InjectionUsecaseUser.usecaseUser;

    return Drawer(
      child: FutureBuilder(
        future: _loadData(usecaseUser),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            final data = snapshot.data as Map<String, dynamic>;
            final comptesList = data['comptesList'] as List<Etudiant>;
            final infosProfil = data['infosProfil'] as UserProfile;
            final infosCompte = data['infosCompte'] as Etudiant;

            bool showAddAccount = false;
            Map<String, bool> comptesSelection = {};

            // Initialisation de la sélection
            for (var compte in comptesList) {
              comptesSelection[compte.niveau] = false;
            }

            final theme = Theme.of(context);

            return StatefulBuilder(
              builder: (context, setState) {
                return ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    // HEADER
                    SizedBox(
                      height: 270,
                      child: DrawerHeader(
                        decoration: BoxDecoration(
                          color: theme.primaryColor, // couleur du thème
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Profil + compte + flèche
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Photo Profil locale
                                Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    image: DecorationImage(
                                      image: AssetImage(
                                        infosProfil.photo!.isNotEmpty
                                            ? infosProfil.photo!
                                            : 'assets/images/default/Etudiant/DefaultUser/Poo.jpeg',
                                      ),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        '${infosProfil.nomUser} ${infosProfil.prenomUser}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        infosProfil.email,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(color: Colors.white70),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            // Compte utilisateur
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  infosCompte.universiter,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    // color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  infosCompte.faculter,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    // color: Colors.white70,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${infosCompte.filliere} - ${infosCompte.niveau}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    // color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            // Toggle comptes supplémentaires
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Comptes Universitaire',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    // color: Colors.white,
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(
                                    showAddAccount
                                        ? Icons.keyboard_arrow_up
                                        : Icons.keyboard_arrow_down,
                                    // color: Colors.white,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      showAddAccount = !showAddAccount;
                                    });
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Comptes supplémentaires
                    if (showAddAccount)
                      ...comptesList.map(
                        (compte) => CheckboxListTile(
                          value: comptesSelection[compte.niveau] ?? false,
                          title: Text(
                            '${compte.filliere} - ${compte.niveau}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                // color: Colors.white,
                              ),
                            ),
                          subtitle: Text(
                            compte.faculter,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                // color: Colors.white,
                              ),
                            ),
                            onChanged: (bool? value) {
                            setState(() {
                              comptesSelection[compte.niveau] = value ?? false;
                            });
                          },
                          secondary: CircleAvatar(
                            backgroundImage: AssetImage(
                              compte.image != null && compte.image!.isNotEmpty
                                  ? compte.image!
                                  : 'assets/images/Poo.jpeg',
                            ),
                          ),
                        ),
                      ),
                    if (showAddAccount)
                      ListTile(
                        leading: const Icon(Icons.add),
                        title: const Text('Ajouter un compte'),
                        onTap: () {},
                      ),
                    const Divider(),
                    ...[
                      {'icon': Icons.home, 'text': 'Accueil'},
                      {'icon': Icons.inventory, 'text': 'Groupes'},
                      {'icon': Icons.history, 'text': 'Recent'},
                      {'icon': Icons.settings, 'text': 'Paramètres'},
                      {'icon': Icons.search, 'text': 'Rechercher'},
                      {'icon': Icons.message, 'text': 'Messagerie'},
                      {'icon': Icons.book, 'text': 'Bibliothèque'},
                      {'icon': Icons.favorite, 'text': 'Favoris'},
                    ].map(
                      (item) => ListTile(
                        leading: Icon(
                          item['icon'] as IconData,
                          color: theme.iconTheme.color,
                        ),
                        title: Text(
                          item['text'] as String,
                          style: theme.textTheme.bodyMedium,
                        ),
                        onTap: () {
                          if (item['text'] == 'Paramètres') {
                            Navigator.push(
                              context,
                              PageRouteBuilder(
                                pageBuilder: (_, __, ___) => ParametrePage(),
                              ),
                            );
                          }
                          if (item['text'] == 'Recent') {
                            Navigator.push(
                              context,
                              PageRouteBuilder(
                                pageBuilder: (_, __, ___) =>
                                    NavigationIntegrationFlowControllers.finish(
                                      selectedIndex: 3,
                                    ),
                              ),
                            );
                          }
                          if (item['text'] == 'Accueil') {
                            Navigator.push(
                              context,
                              PageRouteBuilder(
                                pageBuilder: (_, __, ___) =>
                                    NavigationIntegrationFlowControllers.finish(
                                      selectedIndex: 0,
                                    ),
                              ),
                            );
                          }
                          if (item['text'] == 'Groupes') {
                            Navigator.push(
                              context,
                              PageRouteBuilder(
                                pageBuilder: (_, __, ___) =>
                                    NavigationIntegrationFlowControllers.finish(
                                      selectedIndex: 2,
                                    ),
                              ),
                            );
                          }
                          if (item['text'] == 'Favoris') {
                            Navigator.push(
                              context,
                              PageRouteBuilder(
                                pageBuilder: (_, __, ___) =>
                                    NavigationIntegrationFlowControllers.finish(
                                      selectedIndex: 4,
                                    ),
                              ),
                            );
                          }
                          if (item['text'] == 'Bibliothèque') {
                            Navigator.push(
                              context,
                              PageRouteBuilder(
                                pageBuilder: (_, __, ___) => ParametrePage(),
                              ),
                            );
                          }
                          if (item['text'] == 'Rechercher') {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => SearchPage(),
                              ),
                            );
                          }
                          if (item['text'] == 'Messagerie') {
                            Navigator.push(
                              context,
                              PageRouteBuilder(
                                pageBuilder: (_, __, ___) => SearchPage(),
                              ),
                            );
                          }
                        },
                      ),
                    ),
                  ],
                );
              },
            );
          } else {
            return Center(child: CircularProgressIndicator());
          }
        },
      ),
    );
  }

  static Future<Map<String, dynamic>> _loadData(UsecaseUser usecaseUser) async {
    final comptesList = await usecaseUser.getAllCompte();
    final infosProfil = await usecaseUser.getInfosProfile();
    final infosCompte = await usecaseUser.getInfosCompte();

    return {
      'comptesList': comptesList,
      'infosProfil': infosProfil,
      'infosCompte': infosCompte,
    };
  }
}
