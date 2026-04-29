import 'package:flutter/material.dart';

class Tile {
  static Widget buildListTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Function() onTap,
    required BuildContext context,
  }) {
    final theme = Theme.of(context);
    return Container(
      child: ListTile(
        leading: Icon(icon, color: theme.primaryColor,),
        title: Text(title, style: TextStyle(color: theme.primaryColor),),
        subtitle: Text(subtitle, style: TextStyle(color: theme.primaryColor.withOpacity(0.6)),),
        onTap: onTap,
      ),
    );
  }
}