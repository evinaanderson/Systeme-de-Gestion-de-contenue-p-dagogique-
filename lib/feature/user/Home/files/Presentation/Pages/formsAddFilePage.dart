import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

class AddContentScreen extends StatefulWidget {


  const AddContentScreen({super.key});

  @override
  State<AddContentScreen> createState() => _AddContentScreenState();
}

class _AddContentScreenState extends State<AddContentScreen> {
  final _nameCtrl = TextEditingController();
  final _sectionCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  String _contentType = 'PDF';
  File? _file;

  Future<void> _pickFile() async {
    final result = await FilePicker.pickFiles(withData: false,); //platform.pickFiles(withData: false,);

    if (result != null && result.files.single.path != null) {
      setState(() {
        _file = File(result.files.single.path!);
      });
    }
  }

  void _validate() {
    if (_nameCtrl.text.isEmpty ||
        _sectionCtrl.text.isEmpty ||
        _file == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Champs obligatoires manquants")),
      );
      return;
    }

    final contentData = {
      'type': _contentType,
      'name': _nameCtrl.text,
      'section': _sectionCtrl.text,
      'description': _descCtrl.text,
      'file': _file,
    };

    Navigator.pop(context, contentData);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Ajouter un contenu"),
        backgroundColor: Colors.green,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              value: _contentType,
              items: ['PDF', 'Audio', 'VidšŠo', 'Autre']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) => setState(() => _contentType = v!),
              decoration: const InputDecoration(labelText: "Type de contenu"),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: "Nom du contenu *"),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _sectionCtrl,
              decoration: const InputDecoration(labelText: "Section *"),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descCtrl,
              maxLines: 3,
              decoration:
                  const InputDecoration(labelText: "Description (optionnel)"),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              icon: const Icon(Icons.attach_file),
              label: Text(_file == null
                  ? "Choisir un fichier *"
                  : _file!.path.split('/').last),
              onPressed: _pickFile,
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              icon: const Icon(Icons.check),
              label: const Text("Ajouter"),
              onPressed: _validate,
            )
          ],
        ),
      ),
    );
  }
}