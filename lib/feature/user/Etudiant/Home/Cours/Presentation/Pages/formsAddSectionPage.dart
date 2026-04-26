import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:sgcp/feature/user/Etudiant/Core/Presentation/Widgets/Dialog/snackbar.dart';

class formsAddSectionPage extends StatefulWidget {
  const formsAddSectionPage({super.key});

  @override
  State<formsAddSectionPage> createState() => _formsAddSectionPageState();
}

class _formsAddSectionPageState extends State<formsAddSectionPage> {

  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  final List<String> sections = [
    "2022-2023",
    "2023-2024",
    "2024-2025",
    "2026-2026",
  ];

  String? selecteSection;  


  Future<void> _pickImage() async {
    final XFile? image =
        await _picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
  }

  final _formKey = GlobalKey<FormState>();
  final confCodeUeController = TextEditingController();
  final confDescriptionController = TextEditingController();
  final confNameController = TextEditingController();

  @override
  void dispose() {
    super.dispose();
    confCodeUeController.dispose();
    confDescriptionController.dispose();
    confNameController.dispose();
  }

  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color.fromARGB(255, 96, 228, 89),
        title: const Text("Ajouter une section"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView( // 🔥 corrige aussi l’overflow
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  height: 200,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    color: Colors.grey[300],
                    image: DecorationImage(
                      image: _selectedImage != null
                          ? FileImage(_selectedImage!)
                          : const AssetImage("assets/images/tp.jpeg")
                              as ImageProvider,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),


                Positioned(
                  bottom: 10,
                  right: 10,
                  child: GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),


                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Titre',
                      hintText: 'Entrer le Titre',
                      border: OutlineInputBorder(),
                    ),
                    controller: confCodeUeController,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Veuillez remplir le champ";
                      }
                      return null;
                    },
                  ),
                ),

                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 17),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    gradient: const LinearGradient(
                      colors: [
                        Color.fromARGB(255, 134, 249, 155),
                        Color.fromARGB(255, 96, 228, 89),
                      ],
                    ),
                  ),
                  child: DropdownButtonFormField<String>(
                    value: selecteSection,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                    ),
                    hint: const Text("Choisir une université"),
                    items: sections.map((u) {
                      return DropdownMenuItem(
                        value: u,
                        child: Text(u),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selecteSection = value;
                      });
                    },
                  ),
                ),


                const SizedBox(height: 20),


                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: TextFormField(
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      border: OutlineInputBorder(),
                    ),
                    controller: confDescriptionController,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Veuillez remplir le champ";
                      }
                      return null;
                    },
                  ),
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        CoreSnackbar.showMessage(
                          context,
                          "Opération effectuée avec succès",
                          isSuccess: true,
                        );
                      }
                      FocusScope.of(context).unfocus();
                    },
                    child: const Text('Créer'),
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
