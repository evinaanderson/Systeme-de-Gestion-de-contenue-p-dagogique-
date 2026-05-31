// ============================================================
// forms_update_sous_groupe_page.dart — SGCP v1
// Formulaire de MODIFICATION d'un sous-groupe.
// Valeurs initiales pré-remplies depuis SousGroupeEntiter.
// ============================================================

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sgcp/feature/user/Home/sous%20groupe/Domain/Entite/sous_groupe_entiter.dart';

class FormsUpdateSousGroupePage extends StatefulWidget {
  final SousGroupeEntiter sousGroupe;
  final Future<void> Function(SousGroupeEntiter updated, BuildContext ctx) onSubmit;

  const FormsUpdateSousGroupePage({
    super.key,
    required this.sousGroupe,
    required this.onSubmit,
  });

  @override
  State<FormsUpdateSousGroupePage> createState() =>
      _FormsUpdateSousGroupePageState();
}

class _FormsUpdateSousGroupePageState
    extends State<FormsUpdateSousGroupePage> {
  File? _newCoverImage;     // null = image non changée
  bool  _isSubmitting = false;

  final _formKey   = GlobalKey<FormState>();
  late final TextEditingController _libelleCtrl;
  late final TextEditingController _descCtrl;
  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    // Pré-remplissage avec les valeurs existantes
    _libelleCtrl = TextEditingController(text: widget.sousGroupe.libelle);
    _descCtrl    = TextEditingController(text: widget.sousGroupe.description);
  }

  @override
  void dispose() {
    _libelleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? img = await _picker.pickImage(
      source:       ImageSource.gallery,
      imageQuality: 85,
    );
    if (img != null) setState(() => _newCoverImage = File(img.path));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);

    try {
      // Construire l'entité mise à jour
      final updated = widget.sousGroupe.copyWith(
        libelle:     _libelleCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        // Si une nouvelle image a été choisie on passe son chemin temporaire ;
        // SousGroupeUpdateSqfliteImpl se charge de la copier en binaire.
        image: _newCoverImage?.path ?? widget.sousGroupe.image,
      );

      await widget.onSubmit(updated, context);
      if (!mounted) return;
      Navigator.of(context).pop(true);   // true = données modifiées
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:         Text('Erreur : $e'),
            backgroundColor: Colors.red,
            behavior:        SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  // ── Aperçu de l'image de couverture ──────────────────────
  Widget _buildImagePreview() {
    const height = 160.0;

    // Nouvelle image sélectionnée
    if (_newCoverImage != null) {
      return Image.file(
        _newCoverImage!,
        fit:          BoxFit.cover,
        width:        double.infinity,
        height:       height,
        errorBuilder: (_, __, ___) => _imagePlaceholder(height),
      );
    }

    // Image enregistrée en chemin absolu
    final saved = widget.sousGroupe.image;
    if (saved.isNotEmpty && !saved.startsWith('assets/')) {
      return Image.file(
        File(saved),
        fit:          BoxFit.cover,
        width:        double.infinity,
        height:       height,
        errorBuilder: (_, __, ___) => _imagePlaceholder(height),
      );
    }

    // Asset par défaut
    return Image.asset(
      saved.isNotEmpty
          ? saved
          : 'assets/images/default/Etudiant/DefaultGroupe/Groupe.jpeg',
      fit:    BoxFit.cover,
      width:  double.infinity,
      height: height,
    );
  }

  Widget _imagePlaceholder(double h) => Container(
    width:  double.infinity,
    height: h,
    color:  const Color(0xFFE8EDF2),
    child:  const Center(
      child: Icon(
        Icons.folder_special_outlined,
        size:  52,
        color: Color(0xFFB0BEC5),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme   = Theme.of(context);
    final primary = theme.primaryColor;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation:       0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Modifier le Sous-Groupe',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              widget.sousGroupe.libelle,
              style: const TextStyle(fontSize: 11, color: Colors.white70),
            ),
          ],
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ── Image de couverture ─────────────────────
            _Card(
              title: 'Image de couverture',
              icon:  Icons.image_outlined,
              child: GestureDetector(
                onTap: _isSubmitting ? null : _pickImage,
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(
                        width:  double.infinity,
                        height: 160,
                        child:  _buildImagePreview(),
                      ),
                    ),
                    Positioned(
                      bottom: 10,
                      right:  10,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color:        Colors.black54,
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size:  20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            // ── Informations ────────────────────────────
            _Card(
              title: 'Informations',
              icon:  Icons.info_outline,
              child: Column(
                children: [
                  TextFormField(
                    controller:      _libelleCtrl,
                    textInputAction: TextInputAction.next,
                    enabled:         !_isSubmitting,
                    decoration:      _inputDeco(
                      label: 'Libellé *',
                      hint:  'Ex : TP Semaine 3',
                      icon:  Icons.folder_outlined,
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Champ obligatoire' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller:      _descCtrl,
                    maxLines:        3,
                    textInputAction: TextInputAction.done,
                    enabled:         !_isSubmitting,
                    decoration:      _inputDeco(
                      label: 'Description',
                      hint:  'Décrivez ce sous-groupe…',
                      icon:  Icons.description_outlined,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── Bouton valider ──────────────────────────
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _isSubmitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: _isSubmitting
                    ? const SizedBox(
                        width:  20,
                        height: 20,
                        child:  CircularProgressIndicator(
                          strokeWidth: 2,
                          color:       Colors.white,
                        ),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(
                  _isSubmitting ? 'Sauvegarde…' : 'Enregistrer les modifications',
                  style: const TextStyle(
                    fontSize:   15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDeco({
    required String  label,
    required String  hint,
    required IconData icon,
  }) =>
      InputDecoration(
        labelText:  label,
        hintText:   hint,
        border:     OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        prefixIcon: Icon(icon),
        filled:     true,
        fillColor:  Colors.white,
      );
}

// ── Carte de section ─────────────────────────────────────────
class _Card extends StatelessWidget {
  final String   title;
  final IconData icon;
  final Widget   child;
  const _Card({required this.title, required this.icon, required this.child});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color:        Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color:      Colors.black.withOpacity(0.06),
          blurRadius: 8,
          offset:     const Offset(0, 2),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 8, 0),
          child: Row(
            children: [
              Icon(icon, size: 16, color: Colors.grey.shade600),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize:   12,
                  color:      Colors.grey.shade600,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 12, indent: 14, endIndent: 14),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          child:   child,
        ),
      ],
    ),
  );
}
