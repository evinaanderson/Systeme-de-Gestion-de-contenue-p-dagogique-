import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sgcp/feature/user/Home/ue/Domain/entite/ue_entite.dart';
import 'dart:io';

class FormUpdatePage extends StatefulWidget {
  final UeEntite ue;

  final Function(UeEntite ue, BuildContext context) onPresse;

  const FormUpdatePage({
    super.key, 
    required this.ue, 
    required this.onPresse,
  });

  @override
  State<FormUpdatePage> createState() => _FormUpdatePageState();
}

class _FormUpdatePageState extends State<FormUpdatePage> {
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

  @override
  void initState() {
    super.initState();
    confCodeUeController.text = widget.ue.getCodeUe();
    confNameController.text = widget.ue.getNomUe();
    confDescriptionController.text = widget.ue.getDescription();
    if (widget.ue.getImage() != null) {
      _selectedImage = File(widget.ue.getImage());
    }
  }

  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Modifier une uniter d\'enseignement"),
        // backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            // corrige aussi l’overflow
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  height: 200,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    // color: Colors.grey[300],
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
                      child: const Icon(Icons.camera_alt, color: Colors.white),
                    ),
                  ),
                ),

                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Code de l\'UE',
                      hintText: 'Entrer le code',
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
                      labelText: 'Nom de l\'UE',
                      hintText: 'Entrer le Nom de Ue',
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
                      hintText: 'Entrer une description',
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
                        final updatedUe = UeEntite(
                          codeUe: confCodeUeController.text,
                          nomUe: confNameController.text,
                          description: confDescriptionController.text,
                          localImagePath: "${_selectedImage?.path}",
                          id: widget.ue.getId(),
                          folderPath: widget.ue.getFolderPath(),
                        );
                        widget.onPresse(updatedUe, context);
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
