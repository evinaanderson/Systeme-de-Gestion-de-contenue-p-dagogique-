import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:sgcp/feature/user/Configuration/Themes/Presentation/pages/connection_conf.dart';
import 'package:sgcp/feature/user/Configuration/Themes/controllers/theme_manager.dart';
import 'package:sgcp/feature/user/Connection/Presentation/Pages/social_signup.dart';
import 'package:sgcp/feature/user/Integration/Domaine/Repositories/integration_repositories.dart';
import 'package:sgcp/feature/user/Integration/Presentation/Controllers/navigation_integration_flow_controllers.dart';
// import 'package:sgcp/feature/user/Integration/Presentation/Pages/user_choose_universities_page.dart';
// import 'package:sgcp/feature/user/Connection/Presentation/Pages/user_inscrption.dart';
// import 'package:sgcp/feature/user/Connection/Presentation/controllers/controllers_connection.dart';
import 'package:sgcp/feature/user/Integration/core/injection_dependences.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/implementaion/integration_get_all_universiter.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/model/universite_model_integration.dart';
import 'package:sgcp/feature/user/user/Application/usecase_user.dart';
import 'package:sgcp/feature/user/user/Application/utils/validators.dart';

class LoginPage extends StatefulWidget {
  final UsecaseUser usecaseUser;

  const LoginPage({super.key, required this.usecaseUser});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _isObscured = true;
  final _formKey = GlobalKey<FormState>();
  bool isLoading = false;
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  void _togglePassworldVisibility() {
    setState(() {
      _isObscured = !_isObscured;
    });
  }

  final controller = AppearanceController();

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
              height: 100,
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
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ListView(
            children: [
              Text(
                "Se conneter",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 25),
              ),
              SizedBox(height: 20),
              TextFormField(
                controller: emailController,
                validator: (value) => Validators.validateEmail(value ?? ""),
                decoration: InputDecoration(
                  labelText: 'Email',
                  prefixIcon: const Icon(Icons.person),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: passwordController,
                obscureText: _isObscured,
                validator: (value) => Validators.validatePassword(value ?? ""),
                decoration: InputDecoration(
                  labelText: 'Password',
                  hintText: 'Entrer un mot de passe',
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
                onPressed: isLoading
                    ? null
                    : () async {
                        FocusScope.of(context).unfocus();

                        if (!_formKey.currentState!.validate()) {
                          return;
                        }

                        setState(() {
                          isLoading = true;
                        });

                        try {
                          await widget.usecaseUser.connection(
                            email: emailController.text.trim(),
                            password: passwordController.text.trim(),
                          );

                          if (!mounted) return;

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  NavigationIntegrationFlowControllers.finish(),
                            ),
                          );
                        } on FirebaseAuthException catch (e) {
                          String message = "Erreur inconnue";

                          if (e.code == 'network-request-failed') {
                            message = "Connexion internet requise";
                          }

                          if (e.code == 'wrong-password') {
                            message = "Mot de passe incorrect";
                          } else if (e.code == 'user-not-found' ||
                              e.code == 'invalid-credential') {
                            message = "Mot de passe ou email incorrect";
                          } else if (e.code == 'network-request-failed') {
                            message = "Connexion internet requise";
                          } else {
                            message = "Connexion impossible";
                          }

                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(SnackBar(content: Text(message)));
                        } catch (e) {
                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(SnackBar(content: Text("Erreur: $e")));
                        }
                        if (!mounted) return;
                        setState(() {
                          isLoading = false;
                        });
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
                child: Text(
                  "Vous n'avez pas de compte? Cree un compte",
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
