import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sgcp/feature/user/Configuration/Themes/Presentation/pages/connection_conf.dart';
import 'package:sgcp/feature/user/Configuration/Themes/controllers/theme_manager.dart';
import 'package:sgcp/feature/user/Connection/Presentation/Pages/social_signup.dart';
import 'package:sgcp/feature/user/Connection/Presentation/Pages/user_connection.dart';
import 'package:sgcp/feature/user/Integration/Domaine/Repositories/integration_repositories.dart';
import 'package:sgcp/feature/user/Integration/Presentation/Controllers/navigation_integration_flow_controllers.dart';
import 'package:sgcp/feature/user/Integration/core/injection_dependences.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/implementaion/integration_get_all_universiter.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/model/universite_model_integration.dart';
import 'package:sgcp/feature/user/user/Application/usecase_user.dart';
import 'package:sgcp/feature/user/user/Application/utils/validators.dart';
import 'package:shared_preferences/shared_preferences.dart';
// ==========================
// SIGN UP PAGE
// ==========================

class SignUpPage extends StatefulWidget {
  final AppearanceController controller;
  final UsecaseUser usecaseUser;
  const SignUpPage({
    super.key,
    required this.controller,
    required this.usecaseUser,
  });

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  bool isLoading = false;


  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
  }


  bool _isObscured = true;
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController matriculeController = TextEditingController();
  final TextEditingController prenomController = TextEditingController();

  List<UniversiteModelIntegration> universites = [];

  late UniversityRepositories universityRepo;

  Future<void> loadingUniversites() async {
    universityRepo = IntegrationGetAllUniversiter();
    final data = await universityRepo.getAllUniversities();
    setState(() {
      universites = data;
    });
  }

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
              height: 100,
              child: SvgPicture.asset(
                'assets/images/logos/logo1.svg',
                fit: BoxFit.contain,
              ),
            ),
            SizedBox(),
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
      body: SafeArea(
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [

                /// =========================
                /// TITRE + PHOTO
                /// =========================

                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [

                    Expanded(
                      child: Text(
                        "S'inscrire",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 25,
                        ),
                      ),
                    ),

                    Stack(
                      children: [

                        Container(
                          width: 90,
                          height: 90,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.grey[300],
                            image: DecorationImage(
                              image: _selectedImage != null
                                  ? FileImage(_selectedImage!)
                                  : const AssetImage(
                                      "assets/images/tp.jpeg",
                                    ) as ImageProvider,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),

                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: _pickImage,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.black54,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.camera_alt,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                /// =========================
                /// NOM
                /// =========================

                TextFormField(
                  controller: nameController,
                  validator: (value) =>
                      Validators.validateName(value ?? ""),
                  decoration: InputDecoration(
                    labelText: 'Nom',
                    prefixIcon: const Icon(Icons.person),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                /// =========================
                /// PRENOM
                /// =========================

                TextFormField(
                  controller: prenomController,
                  validator: (value) =>
                      Validators.validateName(value ?? ""),
                  decoration: InputDecoration(
                    labelText: 'Prenom',
                    prefixIcon: const Icon(Icons.person),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                /// =========================
                /// MATRICULE
                /// =========================

                TextFormField(
                  controller: matriculeController,
                  validator: (value) =>
                      Validators.validateMatricule(value ?? ""),
                  decoration: InputDecoration(
                    labelText: 'Matricule',
                    prefixIcon: const Icon(Icons.key),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                /// =========================
                /// EMAIL
                /// =========================

                TextFormField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) =>
                      Validators.validateEmail(value ?? ""),
                  decoration: InputDecoration(
                    labelText: 'Email',
                    prefixIcon: const Icon(Icons.email),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                /// =========================
                /// PASSWORD
                /// =========================

                TextFormField(
                  controller: passwordController,
                  obscureText: _isObscured,
                  validator: (value) =>
                      Validators.validatePassword(value ?? ""),
                  decoration: InputDecoration(
                    labelText: 'Password',
                    hintText: 'Entrer un mot de passe',
                    prefixIcon: const Icon(Icons.lock),
                    suffixIcon: IconButton(
                      onPressed: _togglePassworldVisibility,
                      icon: Icon(
                        _isObscured
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                /// =========================
                /// BUTTON
                /// =========================

                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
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

                              await widget.usecaseUser.inscription(
                                nom:
                                  nameController.text.trim(),
                                prenom:
                                    prenomController.text.trim(),
                                matricule:
                                    matriculeController.text.trim(),
                                email:
                                    emailController.text.trim(),
                                password:
                                    passwordController.text.trim(), 
                                photo: _selectedImage != null ? _selectedImage!.path : "assets/images/tp.jpeg",
                              );

                              if (!mounted) return;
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

                              ScaffoldMessenger.of(context)
                                  .showSnackBar(
                                const SnackBar(
                                  content:
                                      Text("Inscription réussie"),
                                ),
                              );

                            } on FirebaseAuthException catch (e) {

                              String message = "Erreur inconnue";

                              if (e.code == 'network-request-failed') {
                                message = "Connexion internet requise";
                              }

                              if (e.code =='email-already-in-use') {
                                message = "Cet email est déjà utilisé";
                              }

                              ScaffoldMessenger.of(context)
                                  .showSnackBar(
                                SnackBar(content: Text(message)),
                              );

                            } catch (e) {

                              ScaffoldMessenger.of(context)
                                  .showSnackBar(
                                SnackBar(
                                  content: Text("Erreur: $e"),
                                ),
                              );

                            }

                            if (!mounted) return;

                            setState(() {
                              isLoading = false;
                            });
                          },
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(12),
                      ),
                    ),
                    child: isLoading
                        ? const CircularProgressIndicator()
                        : const Text("S'inscrire"),
                  ),
                ),

                const SizedBox(height: 20),

                const Center(
                  child: Text("Ou S'inscrire avec"),
                ),

                const SizedBox(height: 16),

                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceEvenly,
                  children: [

                    SocialLoginButton(
                      iconPath:
                          'assets/images/logos/google.svg',
                      onTap: () {},
                    ),

                    SocialLoginButton(
                      iconPath:
                          'assets/images/logos/facebook.svg',
                      onTap: () {},
                    ),

                    SocialLoginButton(
                      iconPath:
                          'assets/images/logos/apple.svg',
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
                        builder: (_) => NavigationIntegrationFlowControllers.login(),
                      ),
                    );
                  },
                  child: const Text(
                    "Vous avez déjà un compte ? Se connecter",
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}