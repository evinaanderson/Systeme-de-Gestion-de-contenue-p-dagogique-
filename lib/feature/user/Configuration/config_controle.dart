
// import 'package:flutter/material.dart';

// // class AppearanceController { 

// //   static final AppearanceController instance = AppearanceController.(); 
// //   factory AppearanceController() => instance; AppearanceController.();

// //   String theme = 'light';
// //   String font = 'Roboto'; 
// //   String language = 'en'; 
// // }

// class AppearanceSettingsPage extends StatefulWidget { const AppearanceSettingsPage({super.key});

//   @override State<AppearanceSettingsPage> createState() => _AppearanceSettingsPageState(); }

// class _AppearanceSettingsPageState extends State<AppearanceSettingsPage> { final controller = AppearanceController();

//   @override Widget build(BuildContext context) { 
//     return Scaffold( 
//       appBar: AppBar(
//         title: const Text('Apparence')), 
//         body: ListView( 
//           padding: const EdgeInsets.all(16), 
//           children: [ 
//             _title('🎨 Thème'), 
//             _themeTile('Blue Water', 'blueWater'), 
//             _themeTile('Red Fire', 'redFire'),
//             _themeTile('Green Forest', 'greenForest'), 
//             _themeTile('Yellow Bleach', 'yellowBleach'), 
//             _themeTile('Purple Top', 'purpleTop'), 
//             _themeTile('Light', 'light'), 
//             _themeTile('Dark', 'dark'),
//             const SizedBox(height: 30),
//             _title('🔤 Police'),
//             _fontTile('Roboto'),
//             _fontTile('Poppins'),
//             _fontTile('Montserrat'),
//             _fontTile('Oswald'),
//             _fontTile('Lato'),
//             const SizedBox(height: 30),
//             _title('🌍 Langue'),
//             _langTile('Français', 'fr'),
//             _langTile('English', 'en'),
//           ],
//     ),
//   );

//   }

//   Widget _title(String text) { 
//     return Padding( 
//       padding: const EdgeInsets.only(bottom: 10), 
//       child: Text(
//         text, 
//         style: const TextStyle(
//           fontSize: 18, 
//           fontWeight: FontWeight.bold
//         )
//       ), 
//     );
//   }

//   Widget _themeTile(String label, String value) {
//     return RadioListTile<String>( 
//       title: Text(label), 
//       value: value, 
//       groupValue: controller.theme, 
//       onChanged: (val) { 
//         setState(() { 
//           controller.theme = val!; 
//         }); 
//       }, 
//     ); 
//   }

//   Widget _fontTile(String font) {
//     return RadioListTile<String>( 
//       title: Text(font), 
//       value: font, 
//       groupValue: controller.font, 
//       onChanged: (val) { 
//         setState(() { 
//           controller.font = val!; 
//         }); 
//       }, 
//     ); 
//   }

//   Widget _langTile(String label, String code) { 
//     return RadioListTile<String>( 
//       title: Text(label), 
//       value: code, 
//       groupValue: controller.language, 
//       onChanged: (val) { 
//         setState(() { 
//           controller.language = val!; 
//         }); 
//       }, 
//     ); 
//   } 

// }
