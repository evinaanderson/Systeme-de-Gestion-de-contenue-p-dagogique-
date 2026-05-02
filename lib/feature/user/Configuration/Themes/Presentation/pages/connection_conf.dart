import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sgcp/feature/user/Configuration/Themes/controllers/theme_manager.dart';

class ConnectionConf extends StatelessWidget {
  const ConnectionConf({super.key});

  @override
  Widget build(BuildContext context) {
    // final controller = AppearanceController();

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // BackButton(),
            Container(
              width: 120, 
              height:100,
              child: SvgPicture.asset(
                'assets/images/logos/logo1.svg',
                fit: BoxFit.contain,
              ),
            ),
            SizedBox()
          ],
        ),
      ),
      body: ListView(
        children: [
          _section("Thème", context),

          _themeTile("💦  Bleu mere", "bleu", Colors.blue),
          _themeTile("🔥  Rouge Feu", "rouge", Colors.red),
          _themeTile("🌿  Vert foret", "vert", Colors.green),
          _themeTile("🌕  Orange plage", "orange", Colors.orange),
          _themeTile(
            "🟣  Violet Top",
            "purple",
            const Color.fromARGB(255, 233, 34, 239),
          ),
          _themeTile("🌙  Nuit", "nuit", Colors.grey),
          _themeTile("🌞  Light", "light", Color.fromARGB(255, 108, 104, 104)),

          _section("Police", context),

          _fontTile("Poppins"),
          _fontTile("Roboto"),
          _fontTile("Montserrat"),

          _section("Selection une langue", context),

          _langTile("Français", "fr"),
          _langTile("English", "en"),
        ],
      ),
    );
  }

  // ================= UI =================

  Widget _section(String text, BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      color: theme.colorScheme.surfaceVariant.withOpacity(0.95),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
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
