import 'package:flutter/material.dart';
import 'package:sgcp/feature/user/Configuration/Themes/Presentation/pages/config_theme.dart';
import 'package:sgcp/feature/user/Configuration/Themes/Domaine/colors/app_theme.dart';
import 'package:sgcp/feature/user/Configuration/Themes/controllers/theme_manager.dart';
import 'package:sgcp/feature/user/Configuration/parametre_page.dart';
import 'package:sgcp/feature/user/Connection/Presentation/Pages/user_inscrption.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppearanceController().load();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppearanceController();

    return ValueListenableBuilder(
      valueListenable: controller.theme,
      builder: (context, themeValue, _) {
        return ValueListenableBuilder(
          valueListenable: controller.font,
          builder: (context, fontValue, __) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: _getTheme(themeValue, fontValue),
              // home: const AppearancePage(),home:
              home: SignUpPage(controller: controller),//const AppearancePage(),
            );
          },
        );
      },
    );
  }

  ThemeData _getTheme(String theme, String font) {
    ThemeData base;

    switch (theme) {
      case 'bleu':
        base = AppThemes.blueWater;
        break;
      case 'rouge':
        base = AppThemes.redFire;
        break;
      case 'vert':
        base = AppThemes.greenForest;
        break;
      case 'orange':
        base = AppThemes.yellowBleach;
        break;
      case 'purple':
        base = AppThemes.purpleTop;
        break;
      case 'nuit':
        base = AppThemes.dark;
        break;
      case 'light':
        base = AppThemes.light;
        break;
      default:
        base = AppThemes.light;
    }

    return base.copyWith(
      textTheme: base.textTheme.apply(fontFamily: font),
    );
  }
}















































// import 'package:flutter/material.dart';

// class EnseignantHomePage extends StatefulWidget {
//   @override
//   State<EnseignantHomePage> createState() => _EnseignantHomePageState();
// }

// class _EnseignantHomePageState extends State<EnseignantHomePage> {
//   final String nomEnseignant = "Dr. MBALLA";

//   final List<Map<String, dynamic>> ues = [
//     {
//       'code': 'INF231',
//       'nom': 'Algorithmique 2',
//       'niveau': 'L2',
//       'effectif': 120,
//       'chapitres': 12,
//       'chapitresFinis': 7,
//       'tpTotal': 4,
//       'tpRendus': 2,
//       'prochainCours': 'Lun 28/04 8h-11h',
//       'absences': 18,
//     },
//     {
//       'code': 'INF321',
//       'nom': 'Base de Données',
//       'niveau': 'L3',
//       'effectif': 95,
//       'chapitres': 10,
//       'chapitresFinis': 10,
//       'tpTotal': 3,
//       'tpRendus': 3,
//       'prochainCours': 'Mar 29/04 13h-16h',
//       'absences': 5,
//     },
//   ];

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('SGCP Enseignant'),
//         backgroundColor: Color(0xFF1565C0),
//         actions: [
//           IconButton(icon: Icon(Icons.notifications_none), onPressed: () {}),
//           IconButton(icon: Icon(Icons.person), onPressed: () {}),
//         ],
//       ),
//       body: ListView(
//         padding: EdgeInsets.all(16),
//         children: [
//           // 1. Carte Bienvenue + Alertes
//           Card(
//             child: Padding(
//               padding: EdgeInsets.all(16),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     'Bonjour, $nomEnseignant',
//                     style: Theme.of(context).textTheme.titleLarge,
//                   ),
//                   SizedBox(height: 12),
//                   _buildAlerteItem(
//                     '3 comptes-rendus en attente',
//                     Icons.report_problem,
//                     Colors.orange,
//                   ),
//                   _buildAlerteItem(
//                     'TP3 INF231 à corriger',
//                     Icons.assignment_late,
//                     Colors.red,
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           SizedBox(height: 24),

//           // 2. Actions Rapides Métier
//           Text(
//             'Actions',
//             style: Theme.of(
//               context,
//             ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
//           ),
//           SizedBox(height: 12),
//           GridView.count(
//             crossAxisCount: 2,
//             shrinkWrap: true,
//             physics: NeverScrollableScrollPhysics(),
//             crossAxisSpacing: 12,
//             mainAxisSpacing: 12,
//             childAspectRatio: 1.4,
//             children: [
//               _buildActionCard(
//                 'Faire l\'appel',
//                 Icons.how_to_reg,
//                 Colors.teal,
//                 () {},
//               ),
//               _buildActionCard(
//                 'Déposer cours',
//                 Icons.upload_file,
//                 Colors.blue,
//                 () {},
//               ),
//               _buildActionCard(
//                 'Lancer TP',
//                 Icons.science,
//                 Colors.purple,
//                 () {},
//               ),
//               _buildActionCard(
//                 'Compte rendu',
//                 Icons.send_to_mobile,
//                 Colors.green,
//                 () {},
//               ),
//             ],
//           ),
//           SizedBox(height: 24),

//           // 3. Mes UE avec progression pédagogique
//           Text(
//             'Mes UE - Semestre 1',
//             style: Theme.of(
//               context,
//             ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
//           ),
//           SizedBox(height: 8),
//           ...ues.map((ue) => _buildUeCard(ue)).toList(),
//         ],
//       ),
//       bottomNavigationBar: BottomNavigationBar(
//         type: BottomNavigationBarType.fixed,
//         items: [
//           BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Accueil'),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.folder_copy),
//             label: 'Cours',
//           ),
//           BottomNavigationBarItem(icon: Icon(Icons.groups), label: 'Présence'),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.history_edu),
//             label: 'Archives',
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildUeCard(Map<String, dynamic> ue) {
//     double progressionCours = ue['chapitresFinis'] / ue['chapitres'];
//     return Card(
//       margin: EdgeInsets.only(bottom: 12),
//       child: Padding(
//         padding: EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   '${ue['code']} - ${ue['nom']}',
//                   style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//                 ),
//                 Chip(
//                   label: Text(ue['niveau']),
//                   backgroundColor: Colors.blue[50],
//                 ),
//               ],
//             ),
//             SizedBox(height: 8),
//             Text(
//               'Prochain cours: ${ue['prochainCours']}',
//               style: TextStyle(color: Colors.grey[700]),
//             ),
//             SizedBox(height: 12),

//             // Progression cours
//             Row(
//               children: [
//                 Icon(Icons.menu_book, size: 18, color: Colors.grey[600]),
//                 SizedBox(width: 8),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         'Avancement: ${ue['chapitresFinis']}/${ue['chapitres']} chapitres',
//                       ),
//                       SizedBox(height: 4),
//                       LinearProgressIndicator(value: progressionCours),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//             SizedBox(height: 12),

//             // Stats TP + Absences
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceAround,
//               children: [
//                 _buildMiniStat(
//                   'TP rendus',
//                   '${ue['tpRendus']}/${ue['tpTotal']}',
//                   Icons.science,
//                 ),
//                 _buildMiniStat('Effectif', '${ue['effectif']}', Icons.groups),
//                 _buildMiniStat(
//                   'Absents moy.',
//                   '${ue['absences']}',
//                   Icons.person_off,
//                   color: Colors.orange,
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildAlerteItem(String text, IconData icon, Color color) {
//     return Padding(
//       padding: EdgeInsets.symmetric(vertical: 4),
//       child: Row(
//         children: [
//           Icon(icon, color: color, size: 20),
//           SizedBox(width: 8),
//           Expanded(child: Text(text)),
//         ],
//       ),
//     );
//   }

//   Widget _buildActionCard(
//     String label,
//     IconData icon,
//     Color color,
//     VoidCallback onTap,
//   ) {
//     return InkWell(
//       onTap: onTap,
//       child: Card(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(icon, color: color, size: 32),
//             SizedBox(height: 8),
//             Text(
//               label,
//               textAlign: TextAlign.center,
//               style: TextStyle(fontWeight: FontWeight.w500),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildMiniStat(
//     String label,
//     String value,
//     IconData icon, {
//     Color? color,
//   }) {
//     return Column(
//       children: [
//         Icon(icon, size: 20, color: color ?? Colors.grey[700]),
//         SizedBox(height: 4),
//         Text(value, style: TextStyle(fontWeight: FontWeight.bold)),
//         Text(label, style: TextStyle(fontSize: 11, color: Colors.grey[600])),
//       ],
//     );
//   }
// }











































// import 'package:flutter/material.dart';

// class TeacherHomePage extends StatefulWidget {
//   const TeacherHomePage({super.key});

//   @override
//   State<TeacherHomePage> createState() => _TeacherHomePageState();
// }

// class _TeacherHomePageState extends State<TeacherHomePage> {
//   // Exemple de données simulées
//   final List<Map<String, dynamic>> courses = [
//     {
//       "title": "Programmation Flutter",
//       "progress": 0.6,
//       "status": "En cours",
//       "tpCount": 2,
//       "examCount": 1,
//       "session": "Semestre 1",
//     },
//     {
//       "title": "Base de données",
//       "progress": 1.0,
//       "status": "Terminé",
//       "tpCount": 3,
//       "examCount": 2,
//       "session": "Semestre 2",
//     },
//   ];

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Accueil Enseignant"),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.notifications),
//             onPressed: () {
//               // Notifications ou rappels
//             },
//           ),
//         ],
//       ),
//       floatingActionButton: FloatingActionButton(
//         child: const Icon(Icons.qr_code),
//         onPressed: () {
//           // Générer QR code pour présence
//         },
//       ),
//       body: ListView(
//         padding: const EdgeInsets.all(16),
//         children: [
//           const Text(
//             "Cours en cours",
//             style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//           ),
//           const SizedBox(height: 10),
//           ...courses.map((course) => _buildCourseCard(course)).toList(),
//         ],
//       ),
//     );
//   }

//   Widget _buildCourseCard(Map<String, dynamic> course) {
//     return Card(
//       margin: const EdgeInsets.symmetric(vertical: 8),
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               course["title"],
//               style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 6),
//             LinearProgressIndicator(
//               value: course["progress"],
//               minHeight: 6,
//               backgroundColor: Colors.grey[300],
//               color: course["progress"] == 1.0 ? Colors.green : Colors.blue,
//             ),
//             const SizedBox(height: 8),
//             Wrap(
//               spacing: 12,
//               children: [
//                 _infoChip(Icons.menu_book, "TP: ${course["tpCount"]}"),
//                 _infoChip(Icons.quiz, "Exam: ${course["examCount"]}"),
//                 _infoChip(Icons.school, "Session: ${course["session"]}"),
//               ],
//             ),
//             const SizedBox(height: 8),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.end,
//               children: [
//                 TextButton.icon(
//                   icon: const Icon(Icons.visibility),
//                   label: const Text("Voir cours"),
//                   onPressed: () {
//                     // Naviguer vers page détails du cours
//                   },
//                 ),
//                 TextButton.icon(
//                   icon: const Icon(Icons.assignment),
//                   label: const Text("Compte rendu"),
//                   onPressed: () {
//                     // Naviguer vers page compte-rendu
//                   },
//                 ),
//               ],
//             )
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _infoChip(IconData icon, String label) {
//     return Chip(
//       avatar: Icon(icon, size: 16),
//       label: Text(label),
//     );
//   }
// }
