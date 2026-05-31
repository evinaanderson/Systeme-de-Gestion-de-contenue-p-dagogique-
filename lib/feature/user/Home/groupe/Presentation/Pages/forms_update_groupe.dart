import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import 'package:sgcp/feature/user/Home/groupe/Domain/Entite/groupes_entiter.dart';

// import 'package:systeme_de_gestion_des_contenus_pedagogiques/feature/user/Home/Core/Presentation/Widgets/Dialog/snackbar.dart';

class FormsUpdateGroupe extends StatefulWidget {

  final GroupesEntiter ge;
  final Future<void> Function(GroupesEntiter, BuildContext) onPresse;

  const FormsUpdateGroupe({
    super.key,
    required this.ge,
    required this.onPresse,
    });

  @override
  State<FormsUpdateGroupe> createState() => _FormsUpdateGroupeState();
}

class _FormsUpdateGroupeState extends State<FormsUpdateGroupe> {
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
  final confTitreController = TextEditingController();
  final confDescriptionController = TextEditingController();

  @override
  void dispose() {
    super.dispose();
    confDescriptionController.dispose();
  }

  @override
  void initState() {
    super.initState();
    confTitreController.text = widget.ge.getTitre    ();
    confDescriptionController.text = widget.ge.getDescription();
    _selectedImage = File(widget.ge.getImage());

  }

  Widget build(BuildContext context) {
    
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.primaryColor,
        title: const Text("Ajouter un Groupe"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            // 🔥 corrige aussi l’overflow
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
                      child: const Icon(Icons.camera_alt, color: Colors.white),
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
                    controller: confTitreController,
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
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        final updatedGroupe = GroupesEntiter(
                          titre: confTitreController.text,
                          description: confDescriptionController.text,
                          image: "${_selectedImage?.path}",
                          id: widget.ge.getId(),
                          path: widget.ge.getPath(),
                          numberSousGroupe: widget.ge.getNombreSousGroupe()
                        );
                       await widget.onPresse(updatedGroupe, context);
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
