// // import 'package:flutter/material.dart';

// // class MyDrawer {

// // static Drawer hamburger(BuildContext context){
// //   return Drawer(
// //         child: ListView(
// //           padding: EdgeInsets.zero,
// //           children: [
// //             DrawerHeader(
// //               decoration: BoxDecoration(
// //                 color: Colors.green,
// //               ),
// //               child: Text(
// //                 "Menu",
// //                 // style: MyFontStyle.titre(),
// //               ),
// //             ),
// //             ListTile(
// //               leading: Icon(
// //                 Icons.home,
// //                 color: Colors.black,
// //                 ),
// //               title: Text(
// //                 'Accueil',
// //                   // style: MyFontStyle.titre(bold: false),
// //               ),
// //               onTap: (){
// //                 // Navigator.push(
// //                 //   context, 
// //                 //   PageRouteBuilder(
// //                 //     pageBuilder: (_, __, ___) => UePage(),
// //                 //   )
// //                 // );
// //               },
// //             ),
// //             ListTile(
// //               leading: Icon(
// //                 Icons.inventory,
// //                 color: Colors.black,
// //               ),
// //               title: Text(
// //                 'Groupes',
// //                 // style: MyFontStyle.titre(bold: false),
// //               ),
// //               onTap: () async{
// //                 // Navigator.push(
// //                 //   context, 
// //                 //   PageRouteBuilder(
// //                 //     pageBuilder: (_, __, ___) => UePage(selectedIndex: 2),
// //                 //   )
// //                 // );
// //                 },
// //             ),
// //             ListTile(
// //               leading: Icon(
// //                 Icons.history,
// //                 color: Colors.black,
// //               ),
// //               title: Text(
// //                 'Recent',
// //                 // style: MyFontStyle.titre(bold: false),
// //               ),
// //               onTap: (){
// //                 // Navigator.push(
// //                 //   context, 
// //                 //   PageRouteBuilder(
// //                 //     pageBuilder: (_, __, ___) => UePage(selectedIndex: 3),
// //                 //   )
// //                 // );
// //                 },
// //             ),
// //             ListTile(
// //               leading: Icon(
// //                 Icons.settings,
// //                 color: Colors.black,
// //               ),
// //               title: Text(
// //                 'Parametre',
// //                 // style: MyFontStyle.titre(bold: false),
// //               ),
// //               onTap: (){

// //               },
// //             ),
// //             ListTile(
// //               leading: Icon(
// //                 Icons.search,
// //                 color: Colors.black,
// //               ),
// //               title: Text(
// //                 'Rechercher',
// //                 // style: MyFontStyle.titre(bold: false),
// //               ),
// //               onTap: (){
// //               },
// //             ),
// //             ListTile(
// //               leading: Icon(
// //                 Icons.search,
// //                 color: Colors.black,
// //               ),
// //               title: Text(
// //                 'Messagerie',
// //                 // style: MyFontStyle.titre(bold: false),
// //               ),
// //               onTap: (){
// //               },
// //             ),
// //             ListTile(
// //               leading: Icon(
// //                 Icons.search,
// //                 color: Colors.black,
// //               ),
// //               title: Text(
// //                 'Bibliotheque',
// //                 // style: MyFontStyle.titre(bold: false),
// //               ),
// //               onTap: (){
// //               },
// //             ),
// //             ListTile(
// //               leading: Icon(
// //                 Icons.search,
// //                 color: Colors.black,
// //               ),
// //               title: Text(
// //                 'Favories',
// //                 // style: MyFontStyle.titre(bold: false),
// //               ),
// //               onTap: (){
// //               },
// //             ),
// //           ],
// //         ),
// //       );
// // }

// // }


// import 'package:flutter/material.dart';

// class MyDrawer {
//   // infosProfil : { 'photo': String, 'nom': String, 'email': String }
//   // infosCompte : { 'universite': String, 'faculte': String, 'filiere': String, 'niveau': String }
//   // comptesList : liste des comptes existants pour le CheckboxListTile
//   static Drawer hamburger(
//       BuildContext context,
//       Map<String, dynamic> infosProfil,
//       Map<String, dynamic> infosCompte,
//       List<Map<String, String>> comptesList) {
//     bool showAddAccount = false;
//     Map<String, bool> comptesSelection = {};

//     // initialisation de la selection
//     for (var compte in comptesList) {
//       comptesSelection[compte['email'] ?? ''] = false;
//     }

//     return Drawer(
//       child: StatefulBuilder(
//         builder: (context, setState) {
//           return ListView(
//             padding: EdgeInsets.zero,
//             children: [
//               // Header
//               DrawerHeader(
//                 decoration: BoxDecoration(
//                   color: Colors.green,
//                 ),
//                 child: Row(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     // Profil Column
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           // Photo
//                           Container(
//                             width: 60,
//                             height: 60,
//                             decoration: BoxDecoration(
//                               borderRadius: BorderRadius.circular(12),
//                               image: DecorationImage(
//                                 image: NetworkImage(
//                                     infosProfil['photo'] ??
//                                         'https://via.placeholder.com/150'),
//                                 fit: BoxFit.cover,
//                               ),
//                             ),
//                           ),
//                           const SizedBox(height: 8),
//                           // Nom utilisateur
//                           Text(
//                             infosProfil['nom'] ?? 'Nom Utilisateur',
//                             style: const TextStyle(
//                                 color: Colors.white,
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.bold),
//                           ),
//                           const SizedBox(height: 4),
//                           // Email
//                           Text(
//                             infosProfil['email'] ?? 'email@example.com',
//                             style:
//                                 const TextStyle(color: Colors.white70, fontSize: 14),
//                           ),
//                         ],
//                       ),
//                     ),
//                     // Compte Column
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             infosCompte['universite'] ?? 'Université',
//                             style: const TextStyle(
//                                 color: Colors.white,
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.bold),
//                           ),
//                           const SizedBox(height: 4),
//                           Text(
//                             infosCompte['faculte'] ?? 'Faculté',
//                             style:
//                                 const TextStyle(color: Colors.white70, fontSize: 14),
//                           ),
//                           const SizedBox(height: 4),
//                           Text(
//                             '${infosCompte['filiere'] ?? 'Filière'} - ${infosCompte['niveau'] ?? 'Niveau'}',
//                             style:
//                                 const TextStyle(color: Colors.white70, fontSize: 14),
//                           ),
//                         ],
//                       ),
//                     ),
//                     // Flèche toggle
//                     IconButton(
//                       icon: Icon(
//                           showAddAccount
//                               ? Icons.keyboard_arrow_up
//                               : Icons.keyboard_arrow_down,
//                           color: Colors.white),
//                       onPressed: () {
//                         setState(() {
//                           showAddAccount = !showAddAccount;
//                         });
//                       },
//                     ),
//                   ],
//                 ),
//               ),

//               // Ajouter un compte (affiché si showAddAccount = true)
//               if (showAddAccount)
//                 ...comptesList.map(
//                   (compte) => CheckboxListTile(
//                     value: comptesSelection[compte['email'] ?? ''] ?? false,
//                     title: Text(compte['nom'] ?? 'Nom'),
//                     subtitle: Text(compte['email'] ?? 'email@example.com'),
//                     onChanged: (bool? value) {
//                       setState(() {
//                         comptesSelection[compte['email'] ?? ''] = value ?? false;
//                       });
//                     },
//                     secondary: CircleAvatar(
//                       backgroundImage: NetworkImage(
//                           compte['photo'] ?? 'https://via.placeholder.com/150'),
//                     ),
//                   ),
//                 ),

//               if (showAddAccount)
//                 ListTile(
//                   leading: const Icon(Icons.add, color: Colors.black),
//                   title: const Text('Ajouter un compte'),
//                   onTap: () {
//                     // action pour ajouter un compte
//                   },
//                 ),

//               const Divider(),

//               // Les autres options
//               ListTile(
//                 leading: const Icon(Icons.home, color: Colors.black),
//                 title: const Text('Accueil'),
//                 onTap: () {},
//               ),
//               ListTile(
//                 leading: const Icon(Icons.inventory, color: Colors.black),
//                 title: const Text('Groupes'),
//                 onTap: () {},
//               ),
//               ListTile(
//                 leading: const Icon(Icons.history, color: Colors.black),
//                 title: const Text('Recent'),
//                 onTap: () {},
//               ),
//               ListTile(
//                 leading: const Icon(Icons.settings, color: Colors.black),
//                 title: const Text('Parametre'),
//                 onTap: () {},
//               ),
//               ListTile(
//                 leading: const Icon(Icons.search, color: Colors.black),
//                 title: const Text('Rechercher'),
//                 onTap: () {},
//               ),
//               ListTile(
//                 leading: const Icon(Icons.message, color: Colors.black),
//                 title: const Text('Messagerie'),
//                 onTap: () {},
//               ),
//               ListTile(
//                 leading: const Icon(Icons.book, color: Colors.black),
//                 title: const Text('Bibliotheque'),
//                 onTap: () {},
//               ),
//               ListTile(
//                 leading: const Icon(Icons.favorite, color: Colors.black),
//                 title: const Text('Favories'),
//                 onTap: () {},
//               ),
//             ],
//           );
//         },
//       ),
//     );
//   }
// }




// // import 'package:flutter/material.dart';

// // class MyDrawer {
// //   /// infosProfil : { 'photo': String, 'nom': String, 'email': String }
// //   /// infosCompte : { 'universite': String, 'faculte': String, 'filiere': String, 'niveau': String }
// //   /// comptesList : liste des comptes existants pour le CheckboxListTile
// //   static Drawer hamburger(
// //       BuildContext context,
// //       Map<String, dynamic> infosProfil,
// //       Map<String, dynamic> infosCompte,
// //       List<Map<String, String>> comptesList) {
// //     bool showAddAccount = false;
// //     Map<String, bool> comptesSelection = {};

// //     // initialisation de la selection
// //     for (var compte in comptesList) {
// //       comptesSelection[compte['email'] ?? ''] = false;
// //     }

// //     return Drawer(
// //       child: StatefulBuilder(
// //         builder: (context, setState) {
// //           return ListView(
// //             padding: EdgeInsets.zero,
// //             children: [
// //               // Header
// //               SizedBox(
// //                 height: 270,
// //                 child: DrawerHeader(
// //                   decoration: BoxDecoration(
// //                     color: Colors.green,
// //                   ),
// //                   padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
// //                   child: Column(
// //                     mainAxisAlignment: MainAxisAlignment.center, // centre verticalement
// //                     crossAxisAlignment: CrossAxisAlignment.stretch, // prend toute la largeur
// //                     children: [
// //                       // Row pour profil + compte + flèche
// //                       Row(
// //                         crossAxisAlignment: CrossAxisAlignment.start,
// //                         children: [
// //                           // Photo Profil
// //                           Container(
// //                             width: 60,
// //                             height: 60,
// //                             decoration: BoxDecoration(
// //                               borderRadius: BorderRadius.circular(12),
// //                               image: DecorationImage(
// //                                 image: NetworkImage(
// //                                     infosProfil['photo'] ?? 'https://via.placeholder.com/150'),
// //                                 fit: BoxFit.cover,
// //                               ),
// //                             ),
// //                           ),
// //                           const SizedBox(width: 12), // espacement entre photo et texte
// //                           // Texte profil centré verticalement
// //                           Expanded(
// //                             child: Column(
// //                               crossAxisAlignment: CrossAxisAlignment.start,
// //                               mainAxisAlignment: MainAxisAlignment.center,
// //                               children: [
// //                                 Text(
// //                                   infosProfil['nom'] ?? 'Nom Utilisateur',
// //                                   maxLines: 1,
// //                                   textAlign: TextAlign.center,
// //                                   overflow: TextOverflow.ellipsis,
// //                                   style: Theme.of(context)
// //                                       .textTheme
// //                                       .titleMedium
// //                                       ?.copyWith(fontWeight: FontWeight.bold, color: Colors.white),
// //                                 ),
// //                                 const SizedBox(height: 4),
// //                                 Text(
// //                                   infosProfil['email'] ?? 'email@example.com',
// //                                   maxLines: 1,
// //                                   overflow: TextOverflow.ellipsis,
// //                                   style: const TextStyle(color: Colors.white70, fontSize: 14),
// //                                 ),
// //                               ],
// //                             ),
// //                           ),
// //                           // Flèche toggle
// //                         ],
// //                       ),
// //                       const SizedBox(height: 16),
// //                       // Texte Compte centré horizontalement
// //                       Column(
// //                         crossAxisAlignment: CrossAxisAlignment.start,
// //                         children: [
// //                           Text(
// //                             infosCompte['universite'] ?? 'Université',
// //                             maxLines: 1,
// //                             textAlign: TextAlign.center,
// //                             overflow: TextOverflow.ellipsis,
// //                             style: const TextStyle(
// //                                 color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
// //                           ),
// //                           const SizedBox(height: 4),
// //                           Text(
// //                             infosCompte['faculte'] ?? 'Faculté',
// //                             maxLines: 1,
// //                             textAlign: TextAlign.center,
// //                             overflow: TextOverflow.ellipsis,
// //                             style: const TextStyle(color: Colors.white70, fontSize: 14),
// //                           ),
// //                           const SizedBox(height: 4),
// //                           Text(
// //                             '${infosCompte['filiere'] ?? 'Filière'} - ${infosCompte['niveau'] ?? 'Niveau'}',
// //                             maxLines: 1,
// //                             textAlign: TextAlign.center,
// //                             overflow: TextOverflow.ellipsis,
// //                             style: const TextStyle(color: Colors.white70, fontSize: 14),
// //                           ),
// //                         ],
// //                       ),
// //                       Container(
// //                         child: Row(
// //                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                           children:[
// //                             Text(
// //                               'Comptes Utilisateur',
// //                                   maxLines: 1,
// //                                   overflow: TextOverflow.ellipsis,
// //                                   style: Theme.of(context)
// //                                       .textTheme
// //                                       .titleMedium
// //                                       ?.copyWith(fontWeight: FontWeight.bold, color: Colors.white),
// //                               ),
// //                             IconButton(
// //                               icon: Icon(
// //                                   showAddAccount
// //                                       ? Icons.keyboard_arrow_up
// //                                       : Icons.keyboard_arrow_down,
// //                                   color: Colors.white),
// //                               onPressed: () {
// //                                 setState(() {
// //                                   showAddAccount = !showAddAccount;
// //                                 });
// //                             },),
// //                           ]
// //                         )
// //                       )
// //                     ],
// //                   ),
// //                 ),
// //               ),

// //               // Ajouter un compte (affiché si showAddAccount = true)
// //               if (showAddAccount)
// //                 ...comptesList.map(
// //                   (compte) => CheckboxListTile(
// //                     value: comptesSelection[compte['email'] ?? ''] ?? false,
// //                     title: Text(compte['nom'] ?? 'Nom'),
// //                     subtitle: Text(compte['email'] ?? 'email@example.com'),
// //                     onChanged: (bool? value) {
// //                       setState(() {
// //                         comptesSelection[compte['email'] ?? ''] = value ?? false;
// //                       });
// //                     },
// //                     secondary: CircleAvatar(
// //                       backgroundImage: NetworkImage(
// //                           compte['photo'] ?? 'https://via.placeholder.com/150'),
// //                     ),
// //                   ),
// //                 ),

// //               if (showAddAccount)
// //                 ListTile(
// //                   leading: const Icon(Icons.add, color: Colors.black),
// //                   title: const Text('Ajouter un compte'),
// //                   onTap: () {
// //                     // action pour ajouter un compte
// //                   },
// //                 ),

// //               const Divider(),

// //               // Les autres options
// //               ListTile(
// //                 leading: const Icon(Icons.home, color: Colors.black),
// //                 title: const Text('Accueil'),
// //                 onTap: () {},
// //               ),
// //               ListTile(
// //                 leading: const Icon(Icons.inventory, color: Colors.black),
// //                 title: const Text('Groupes'),
// //                 onTap: () {},
// //               ),
// //               ListTile(
// //                 leading: const Icon(Icons.history, color: Colors.black),
// //                 title: const Text('Recent'),
// //                 onTap: () {},
// //               ),
// //               ListTile(
// //                 leading: const Icon(Icons.settings, color: Colors.black),
// //                 title: const Text('Parametre'),
// //                 onTap: () {},
// //               ),
// //               ListTile(
// //                 leading: const Icon(Icons.search, color: Colors.black),
// //                 title: const Text('Rechercher'),
// //                 onTap: () {},
// //               ),
// //               ListTile(
// //                 leading: const Icon(Icons.message, color: Colors.black),
// //                 title: const Text('Messagerie'),
// //                 onTap: () {},
// //               ),
// //               ListTile(
// //                 leading: const Icon(Icons.book, color: Colors.black),
// //                 title: const Text('Bibliotheque'),
// //                 onTap: () {},
// //               ),
// //               ListTile(
// //                 leading: const Icon(Icons.favorite, color: Colors.black),
// //                 title: const Text('Favories'),
// //                 onTap: () {},
// //               ),
// //             ],
// //           );
// //         },
// //       ),
// //     );
// //   }
// // }







import 'package:flutter/material.dart';

class MyDrawer {
  /// infosProfil : { 'photo': String, 'nom': String, 'email': String }
  /// infosCompte : { 'universite': String, 'faculte': String, 'filiere': String, 'niveau': String }
  /// comptesList : liste des comptes existants pour le CheckboxListTile
  static Drawer hamburger(
      BuildContext context,
      Map<String, dynamic> infosProfil,
      Map<String, dynamic> infosCompte,
      List<Map<String, String>> comptesList) {
    bool showAddAccount = false;
    Map<String, bool> comptesSelection = {};

    // initialisation de la selection
    for (var compte in comptesList) {
      comptesSelection[compte['email'] ?? ''] = false;
    }

    return Drawer(
      child: StatefulBuilder(
        builder: (context, setState) {
          return ListView(
            padding: EdgeInsets.zero,
            children: [
              // Header
              SizedBox(
                height: 270,
                child: DrawerHeader(
                  decoration: BoxDecoration(
                    color: Colors.green,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center, // centre verticalement
                    crossAxisAlignment: CrossAxisAlignment.stretch, // prend toute la largeur
                    children: [
                      // Row pour profil + compte + flèche
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Photo Profil
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              image: DecorationImage(
                                image: NetworkImage(
                                    infosProfil['photo'] ?? 'https://via.placeholder.com/150'),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12), // espacement entre photo et texte
                          // Texte profil centré verticalement
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  infosProfil['nom'] ?? 'Nom Utilisateur',
                                  maxLines: 1,
                                  textAlign: TextAlign.center,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontWeight: FontWeight.bold, color: Colors.white),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  infosProfil['email'] ?? 'email@example.com',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                                ),
                              ],
                            ),
                          ),
                          // Flèche toggle
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Texte Compte centré horizontalement
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            infosCompte['universite'] ?? 'Université',
                            maxLines: 1,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            infosCompte['faculte'] ?? 'Faculté',
                            maxLines: 1,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white70, fontSize: 14),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${infosCompte['filiere'] ?? 'Filière'} - ${infosCompte['niveau'] ?? 'Niveau'}',
                            maxLines: 1,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white70, fontSize: 14),
                          ),
                        ],
                      ),
                      Container(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children:[
                            Text(
                              'Comptes Utilisateur',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                            IconButton(
                              icon: Icon(
                                  showAddAccount
                                      ? Icons.keyboard_arrow_up
                                      : Icons.keyboard_arrow_down,
                                  color: Colors.white),
                              onPressed: () {
                                setState(() {
                                  showAddAccount = !showAddAccount;
                                });
                            },),
                          ]
                        )
                      )
                    ],
                  ),
                ),
              ),

              // Ajouter un compte (affiché si showAddAccount = true)
              if (showAddAccount)
                ...comptesList.map(
                  (compte) => CheckboxListTile(
                    value: comptesSelection[compte['email'] ?? ''] ?? false,
                    title: Text(compte['nom'] ?? 'Nom'),
                    subtitle: Text(compte['email'] ?? 'email@example.com'),
                    onChanged: (bool? value) {
                      setState(() {
                        comptesSelection[compte['email'] ?? ''] = value ?? false;
                      });
                    },
                    secondary: CircleAvatar(
                      backgroundImage: NetworkImage(
                          compte['photo'] ?? 'https://via.placeholder.com/150'),
                    ),
                  ),
                ),

              if (showAddAccount)
                ListTile(
                  leading: const Icon(Icons.add, color: Colors.black),
                  title: const Text('Ajouter un compte'),
                  onTap: () {
                    // action pour ajouter un compte
                  },
                ),

              const Divider(),

              // Les autres options
              ListTile(
                leading: const Icon(Icons.home, color: Colors.black),
                title: const Text('Accueil'),
                onTap: () {},
              ),
              ListTile(
                leading: const Icon(Icons.inventory, color: Colors.black),
                title: const Text('Groupes'),
                onTap: () {},
              ),
              ListTile(
                leading: const Icon(Icons.history, color: Colors.black),
                title: const Text('Recent'),
                onTap: () {},
              ),
              ListTile(
                leading: const Icon(Icons.settings, color: Colors.black),
                title: const Text('Parametre'),
                onTap: () {},
              ),
              ListTile(
                leading: const Icon(Icons.search, color: Colors.black),
                title: const Text('Rechercher'),
                onTap: () {},
              ),
              ListTile(
                leading: const Icon(Icons.message, color: Colors.black),
                title: const Text('Messagerie'),
                onTap: () {},
              ),
              ListTile(
                leading: const Icon(Icons.book, color: Colors.black),
                title: const Text('Bibliotheque'),
                onTap: () {},
              ),
              ListTile(
                leading: const Icon(Icons.favorite, color: Colors.black),
                title: const Text('Favories'),
                onTap: () {},
              ),
            ],
          );
        },
      ),
    );
  }
}