import 'package:flutter_svg/svg.dart';
import 'package:sgcp/feature/user/Configuration/Themes/Presentation/pages/connection_conf.dart';
import 'package:sgcp/feature/user/Configuration/Themes/controllers/theme_manager.dart';
import 'package:flutter/material.dart';
import 'package:sgcp/feature/user/Connection/Presentation/Pages/social_signup.dart';
import 'package:sgcp/feature/user/Integration/Domaine/Repositories/integration_repositories.dart';
// import 'package:sgcp/feature/user/Integration/Presentation/Pages/user_choose_universities_page.dart';
// import 'package:sgcp/feature/user/Connection/Presentation/Pages/user_inscrption.dart';
// import 'package:sgcp/feature/user/Connection/Presentation/controllers/controllers_connection.dart';
import 'package:sgcp/feature/user/Integration/core/injection_dependences.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/implementaion/integration_get_all_universiter.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/model/universite_model_integration.dart';

class LoginPage extends StatefulWidget {
  final AppearanceController controller;

  LoginPage({super.key, required this.controller});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _isObscured = true;
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  void _togglePassworldVisibility() {
    setState(() {
      _isObscured = !_isObscured;
    });
  }

  List<UniversiteModelIntegration> universites = [];

  late UniversityRepositories universityRepo;

  Future<void> loadingUniversites() async {
    universityRepo = IntegrationGetAllUniversiter();
    final data = await universityRepo.getAllUniversities();
    setState(() {
      universites = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        centerTitle: false,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
        actions: [
          IconButton(
            icon: const Icon(Icons.palette),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ConnectionConf()),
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
              "Se conneter",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 25,
              ),
            ),
            SizedBox(height: 20),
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
              onPressed: () async  {
                AppInjection.init();
                await loadingUniversites();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => Scaffold(
                      body: AppInjection.navigationFlow.goUniversityIntegration(
                        universites, {}
                      ),
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Connexion'),
            ),
            const SizedBox(height: 20),
            const Center(child: Text('Ou se connecter avec')),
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
                Navigator.pop(context);
              },
              child: const Text("Vous n'avez pas de compte? Cree un compte"),
            ),
          ],
        ),
      ),
    );
  }
}
