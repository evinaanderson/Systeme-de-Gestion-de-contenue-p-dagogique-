import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

// ==========================
// 🔘 SOCIAL LOGIN BUTTON WIDGET
// ==========================
class SocialLoginButton extends StatelessWidget {
  final String iconPath;
  final VoidCallback onTap;

  const SocialLoginButton({
    super.key,
    required this.iconPath,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 60,
        height: 60,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade400),
        ),
        child: SvgPicture.asset(iconPath),
      ),
    );
  }
}
