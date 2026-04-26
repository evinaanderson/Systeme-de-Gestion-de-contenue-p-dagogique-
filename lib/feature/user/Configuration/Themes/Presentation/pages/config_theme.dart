import 'package:flutter/material.dart';
import 'package:sgcp/feature/user/Configuration/Themes/controllers/theme_manager.dart';
// import 'appearance_controller.dart';

class AppearancePage extends StatelessWidget {
  const AppearancePage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppearanceController();

    return Scaffold(
      // drawer: FutureBuilder(
      //         future: Future.wait([
      //           widget.usecaseUe.getInfosProfile(),
      //           widget.usecaseUe.getInfosCompte(),
      //           widget.usecaseUe.getAllCompte(),
      //         ]),
      //         builder: (context, snapshot) {
      //           if (!snapshot.hasData) {
      //             return const Drawer(
      //               child: Center(child: CircularProgressIndicator()),
      //             );
      //           }
      //           final data = snapshot.data as List;
      //           return MyDrawer.hamburger(context, data[0], data[1], data[2]);
      //         },
      // ),
      appBar: AppBar(title: Text("Apparences")),
      body: ListView(
        children: [
          _section("Thème"),

          _themeTile("💦  Bleu mere", "bleu", Colors.blue),
          _themeTile("🔥  Rouge Feu", "rouge", Colors.red),
          _themeTile("🌿  Vert foret", "vert", Colors.green),
          _themeTile("🌕  Orange plage", "orange", Colors.orange),
          _themeTile("🟣  Violet Top", "purple", const Color.fromARGB(255, 233, 34, 239)),
          _themeTile("🌙  Nuit", "nuit", Colors.grey),
          _themeTile("🌞  Light", "light", Color.fromARGB(255, 108, 104, 104)),

          _section("Police"),

          _fontTile("Poppins"),
          _fontTile("Roboto"),
          _fontTile("Montserrat"),

          _section("Langue"),

          _langTile("Français", "fr"),
          _langTile("English", "en"),
        ],
      ),
    );
  }

  // ================= UI =================

  Widget _section(String text) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.bold
        ),
      ),
    );
  }

  Widget _themeTile(String title, String value, Color color) {
    final controller = AppearanceController();

    return ValueListenableBuilder(
      valueListenable: controller.theme,
      builder: (_, current, __) {
        final selected = current == value;

        return ListTile(
          title: Text(title),
          trailing: Icon(
            selected ? Icons.radio_button_checked : Icons.radio_button_off,
            color: color,
          ),
          onTap: () => controller.setTheme(value),
        );
      },
    );
  }

  Widget _fontTile(String font) {
    final controller = AppearanceController();

    return ValueListenableBuilder(
      valueListenable: controller.font,
      builder: (_, current, __) {
        final selected = current == font;

        return ListTile(
          title: Text(font, style: TextStyle(fontFamily: font)),
          trailing: Icon(
            selected ? Icons.radio_button_checked : Icons.radio_button_off,
          ),
          onTap: () => controller.setFont(font),
        );
      },
    );
  }

  Widget _langTile(String title, String value) {
    final controller = AppearanceController();

    return ValueListenableBuilder(
      valueListenable: controller.language,
      builder: (_, current, __) {
        final selected = current == value;

        return ListTile(
          title: Text(title),
          trailing: Icon(
            selected ? Icons.radio_button_checked : Icons.radio_button_off,
          ),
          onTap: () => controller.setLanguage(value),
        );
      },
    );
  }
}
