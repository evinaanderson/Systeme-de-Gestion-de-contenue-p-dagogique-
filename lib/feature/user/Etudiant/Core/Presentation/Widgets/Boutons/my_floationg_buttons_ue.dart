import 'package:flutter/material.dart';
import 'package:sgcp/feature/user/Etudiant/Core/Domaine/Entite/floating_boutons_Item_entiter.dart';

class MyFloatingButtonsUe extends StatelessWidget {
  final bool isOpen;
  final List<FloatingBoutonsItemEntiter> items;
  final VoidCallback onMainPressed;

  const MyFloatingButtonsUe({
    super.key,
    required this.isOpen,
    required this.items,
    required this.onMainPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        for (int i = 0; i < items.length; i++)
          if (isOpen)
            Padding(
              padding: EdgeInsets.only(bottom: 65.0 * (i + 1)),
              child: SizedBox(
                width: 42,
                height: 42,
                child: FloatingActionButton(
                  // backgroundColor: Colors.green,
                  // foregroundColor: Colors.white,
                  onPressed: () {
                    items[i].onPressed(context);
                  
                  },
                  child: Icon(items[i].icon, size: 32),
                ),
              ),
            ),
        FloatingActionButton(
          // backgroundColor: Colors.green,
          // foregroundColor: Colors.white,
          onPressed: onMainPressed,
          child: Icon(isOpen ? Icons.close : Icons.add),
        ),
      ],
    );
  }
}


// import 'package:synergie_tech_doc/Features/User/Home/ues/session/presentation/Pages/formsAddCours.dart';
// import 'package:synergie_tech_doc/Features/User/Home/files/Presentation/Pages/formsAddFilePage.dart';
// import 'package:synergie_tech_doc/Features/User/Home/groupes/groupe/Presentation/formsAddGroupe.dart';
// import 'package:synergie_tech_doc/Features/User/Home/ues/session/presentation/Pages/formsAddSectionPage.dart';
// import 'package:synergie_tech_doc/Features/User/Home/ues/ue/Presentation/page/formsAddUePage.dart';

// class MyFloationgButtonsUe extends StatelessWidget {
//   final bool isOpen;
//   final List<IconData> icons;
//   final List<VoidCallback> onMainPressed;

//   const MyFloationgButtonsUe({
//     super.key,
//     required this.isOpen,
//     required this.icons,
//     required this.onMainPressed,
//   });

//   bool isme(BuildContext context){
//     return false;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Stack(
//       alignment: Alignment.bottomRight,
//       children: [
//         for (int icon = 0; icon < icons.length ; icon++)
//           if (isOpen)
//             Padding(
//               padding: EdgeInsets.only(bottom: 65 * (icon + 1)),
//               child: SizedBox(
//                 width: 42,
//                 height: 42,
//                 child: FloatingActionButton(
//                   backgroundColor: Colors.green,
//                   foregroundColor: Colors.white,
//                   onPressed: () async {
//                       if(icon < 2){
//                         await Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (_) => formsAddUePage(),
//                           ),
//                         );
//                       }
//                       if(icon >= 2){
//                         await Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (_) => formsAddGroupePage(),
//                           ),
//                         );
//                       }
//                   },
//                   child: Icon(
//                     icons[icon],
//                     size: 32,
//                   ),
//                 ),
//               ),
//             ),
//         FloatingActionButton(
//           backgroundColor: Colors.green,
//           foregroundColor: Colors.white,
//           onPressed: onMainPressed,
//           child: Icon(isOpen ? Icons.close : Icons.add),
//         ),
//       ],
//     );
//   }
// }
                    // if(indexGroupe == 1){
                    //   if(icon == 0){
                    //     final content = await Navigator.push(
                    //       context,
                    //       MaterialPageRoute(
                    //         builder: (_) => formsAddCourPage(),
                    //       ),
                    //     );
                    //   }else{
                    //     final content = await Navigator.push(
                    //       context,
                    //       MaterialPageRoute(
                    //         builder: (_) => formsAddSectionPage(),
                    //       ),
                    //     );
                    //   }

                    // }
                    // if(indexGroupe == 2){
                    //   final content = await Navigator.push(
                    //   context,
                    //   MaterialPageRoute(
                    //     builder: (_) => AddContentScreen(),
                    //   ),
                    //   );

                    // }