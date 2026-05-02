import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:sgcp/feature/user/Configuration/Themes/controllers/theme_manager.dart';
import 'package:sgcp/feature/user/Core/Presentation/Widgets/Drawer/drawer.dart';
// import 'appearance_controller.dart';

class ConfigLangue extends StatelessWidget {
  const ConfigLangue({super.key});

  @override
  Widget build(BuildContext context) {
    // final controller = AppearanceController();

    return Scaffold(
      drawer: MyDrawer.hamburger(context),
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
          ],
        ),
      ),
      body: ListView(
        children: [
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
