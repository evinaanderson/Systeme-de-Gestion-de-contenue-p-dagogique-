import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import 'package:sgcp/feature/user/Etudiant/Core/Presentation/Widgets/Dialog/snackbar.dart';


class formsAddCourPage extends StatefulWidget {
  const formsAddCourPage({super.key});

  @override
  State<formsAddCourPage> createState() => _formsAddCourPageState();
}

class _formsAddCourPageState extends State<formsAddCourPage> {

  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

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
        title: const Text("Ajouter un Cour"),
        backgroundColor: Color.fromARGB(255, 96, 228, 89),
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
                      labelText: 'chapitre N: ',
                      hintText: 'Entrer le Numero du chapitre',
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
                  margin: const EdgeInsets.only(bottom: 10),
                  child: TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Titre du Cour',
                      hintText: 'Entrer le Titre du Cour',
                      border: OutlineInputBorder(),
                    ),
                    controller: confNameController,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Veuillez remplir le champ";
                      }
                      return null;
                    },
                  ),
                ),

                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: TextFormField(
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      hintText: 'Entrer une Description',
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
