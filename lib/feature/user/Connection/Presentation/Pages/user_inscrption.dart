// import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:sgcp/feature/user/Configuration/Themes/Presentation/pages/connection_conf.dart';
import 'package:sgcp/feature/user/Configuration/Themes/controllers/theme_manager.dart';
import 'package:sgcp/feature/user/Connection/Presentation/Pages/social_signup.dart';
import 'package:sgcp/feature/user/Connection/Presentation/Pages/user_connection.dart';
// ==========================
// SIGN UP PAGE
// ==========================

class SignUpPage extends StatefulWidget {
  final AppearanceController controller;
  SignUpPage({
    super.key,
    required this.controller,
  });

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  bool _isObscured = true;
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController matriculeController = TextEditingController();

  void _togglePassworldVisibility() {
    setState(() {
      _isObscured = !_isObscured;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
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
        actions: [
          IconButton(
            icon: const Icon(Icons.palette),
            onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ConnectionConf(),
                    ),
                  );
                },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            Text(
              "S'inscrire",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 25,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'Nom et Prenom',
                prefixIcon: const Icon(Icons.person),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: matriculeController,
              decoration: InputDecoration(
                labelText: 'Matricule',
                prefixIcon: const Icon(Icons.key_sharp),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: emailController,
              decoration: InputDecoration(
                labelText: 'Email',
                prefixIcon: const Icon(Icons.email),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: passwordController,
              obscureText: _isObscured,
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: const Icon(Icons.lock),
                suffixIcon: IconButton(
                  onPressed: _togglePassworldVisibility,
                  icon: Icon(
                    _isObscured ? Icons.visibility_off : Icons.visibility,
                  ),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('inscription'),
            ),
            const SizedBox(height: 20),
            const Center(child: Text('Ou S\'incrire avec ')),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                SocialLoginButton(
                  iconPath: 'assets/images/logos/google.svg',
                  onTap: () {},
                ),
                SocialLoginButton(
                  iconPath: 'assets/images/logos/facebook.svg',
                  onTap: () {},
                ),
                SocialLoginButton(
                  iconPath: 'assets/images/logos/apple.svg',
                  onTap: () {},
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        LoginPage(controller: widget.controller),
                  ),
                );
              },
              child: const Text("Vous avez deja un Compte? Se connecter"),
            ),
          ],
        ),
      ),
    );
  }
}
