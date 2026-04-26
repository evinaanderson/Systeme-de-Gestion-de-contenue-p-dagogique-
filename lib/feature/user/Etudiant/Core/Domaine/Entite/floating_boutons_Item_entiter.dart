import 'package:flutter/material.dart';

class FloatingBoutonsItemEntiter {
  IconData icon;
  String label;
  Function(BuildContext) onPressed;

  FloatingBoutonsItemEntiter({
    required this.icon,
    required this.onPressed,
    required this.label
  });
}
