// ============================================================
// forms_add_sous_groupe_page.dart — SGCP v3
// Page d'ajout d'un sous-groupe avec :
//   - Sélection de l'image de couverture
//   - Champs Titre + Description
//   - Sélection multiple de fichiers (docs, pdf, images…)
//   - Prévisualisation des fichiers sélectionnés
//   - Suppression individuelle d'un fichier
//   - Indicateur de chargement à la soumission
// ============================================================

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:sgcp/feature/user/Home/groupe/Application/usecase/usecase_groupe.dart';
import 'package:sgcp/feature/user/Home/groupe/Domain/Entite/groupes_entiter.dart';

// ── Modèle léger pour un fichier sélectionné ─────────────────
class SelectedFile {
  final String path;
  final String name;
  final String extension;
  final int sizeBytes;

  SelectedFile({
    required this.path,
    required this.name,
    required this.extension,
    required this.sizeBytes,
  });

  /// Taille lisible (Ko / Mo)
  String get readableSize {
    if (sizeBytes < 1024) return '$sizeBytes o';
    if (sizeBytes < 1024 * 1024) {
      return '${(sizeBytes / 1024).toStringAsFixed(1)} Ko';
    }
    return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} Mo';
  }

  /// Vrai si c'est une image affichable
  bool get isImage => [
    'jpg',
    'jpeg',
    'png',
    'gif',
    'webp',
    'bmp',
  ].contains(extension.toLowerCase());
}

// ── Page principale ───────────────────────────────────────────
class FormsAddSousGroupePage extends StatefulWidget {
  /// Callback appelé à la validation.
  /// Reçoit : titre, description, chemin image couverture, liste chemins fichiers.
  /// Retourne true si la création a réussi.

  // final Future<bool> Function({
  //   required String titre,
  //   required String description,
  //   required String? imagePath,
  //   required List<String> fichiersPaths,
  //   required BuildContext ctx,
  // }) onSubmit;

  UsecaseGroupe usecaseGroupe;

  /// Nom du groupe parent (affiché dans l'AppBar)
  final GroupesEntiter groupesEntiter;

  FormsAddSousGroupePage({
    super.key,
    required this.usecaseGroupe,
    required this.groupesEntiter,
  });

  @override
  State<FormsAddSousGroupePage> createState() => _FormsAddSousGroupePageState();
}

class _FormsAddSousGroupePageState extends State<FormsAddSousGroupePage> {
  // ── State ─────────────────────────────────────────────────
  File? _coverImage;
  bool _filesLoading = false;   // fichiers en cours d'apparition
  bool _isSubmitting = false;

  final _formKey = GlobalKey<FormState>();
  final _titreCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _picker = ImagePicker();

  final List<SelectedFile> _files = [];

  @override
  void dispose() {
    _titreCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  // ── Sélection image de couverture ─────────────────────────
  Future<void> _pickCoverImage() async {
    final XFile? img = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (img != null) setState(() => _coverImage = File(img.path));
  }

  // ── Sélection multiple de fichiers ────────────────────────
  Future<void> _pickFiles() async {
    setState(() => _filesLoading = true); // ← fichiers en cours de chargement
    try {
      final result = await FilePicker.pickFiles(
        allowMultiple: true,
        type: FileType.any,
      );
      if (result == null || result.files.isEmpty) return;

      final newFiles = result.files
          .where((f) => f.path != null)
          .map((f) => SelectedFile(
                path: f.path!,
                name: f.name,
                extension: p.extension(f.name).replaceFirst('.', ''),
                sizeBytes: f.size,
              ))
          .where((nf) => !_files.any((ef) => ef.path == nf.path))
          .toList();

      if (newFiles.isNotEmpty) setState(() => _files.addAll(newFiles));
    } finally {
      setState(() => _filesLoading = false); // ← fichiers chargés
    }
  }

bool get _canSubmit =>
    _titreCtrl.text.trim().isNotEmpty &&
    !_filesLoading &&
    !_isSubmitting;

  // ── Suppression d'un fichier ──────────────────────────────
  void _removeFile(int index) {
    setState(() => _files.removeAt(index));
  }

  // ── Soumission ────────────────────────────────────────────
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);

    try {
      final success = await widget.usecaseGroupe.addSousGroupe(
        chamts: [
          _titreCtrl.text.trim(),
          _descCtrl.text.trim(),
         ],
        imageSousgroupe: _coverImage?.path,
        groupeEntiter: widget.groupesEntiter,
        fichiersPaths: _files.map((f) => f.path).toList(),
        ctx: context,
      );

      if (!mounted) return;

      if (success) {
        Navigator.of(context).pop(true);
      } else {
        _showError("Erreur lors de la création du sous-groupe.");
      }
    } catch (e) {
      if (mounted) _showError("Erreur : $e");
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // BUILD
  // ═══════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.primaryColor;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Ajouter un Sous-Groupe",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            if (widget.groupesEntiter.titre.isNotEmpty)
              Text(
                widget.groupesEntiter.titre,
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
            // ── 1. Image de couverture ──────────────────────
            _SectionCard(
              title: "Image de couverture",
              icon: Icons.image_outlined,
              child: _CoverImagePicker(
                image: _coverImage,
                onTap: _isSubmitting ? null : _pickCoverImage,
              ),
            ),

            const SizedBox(height: 12),

            // ── 2. Informations générales ───────────────────
            _SectionCard(
              title: "Informations",
              icon: Icons.info_outline,
              child: Column(
                children: [
                  // Titre
                  TextFormField(
                    controller: _titreCtrl,
                    onChanged: (_) => setState(() {}),
                    textInputAction: TextInputAction.next,
                    enabled: !_isSubmitting,
                    decoration: _inputDeco(
                      label: 'Titre *',
                      hint: 'Ex : TP Semaine 3',
                      icon: Icons.folder_outlined,
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? "Champ obligatoire"
                        : null,
                  ),
                  const SizedBox(height: 12),
                  // Description
                  TextFormField(
                    controller: _descCtrl,
                    maxLines: 3,
                    textInputAction: TextInputAction.done,
                    enabled: !_isSubmitting,
                    decoration: _inputDeco(
                      label: 'Description *',
                      hint: 'Décrivez le contenu de ce sous-groupe…',
                      icon: Icons.description_outlined,
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? "Champ obligatoire"
                        : null,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // ── 3. Fichiers ─────────────────────────────────
            _SectionCard(
              title: "Fichiers (${_files.length})",
              icon: Icons.attach_file,
              trailing: TextButton.icon(
                onPressed: _isSubmitting ? null : _pickFiles,
                icon: const Icon(Icons.add, size: 18),
                label: const Text("Ajouter"),
                style: TextButton.styleFrom(
                  foregroundColor: primary,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
              ),
              child: _files.isEmpty
                  ? _EmptyFilesHint(onTap: _isSubmitting ? null : _pickFiles)
                  : _FileList(
                      files: _files,
                      onRemove: _isSubmitting ? null : _removeFile,
                    ),
            ),

            const SizedBox(height: 24),

            // ── Bouton valider ──────────────────────────────
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _canSubmit ? _submit : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 2,
                ),
                icon: _isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.create_new_folder_outlined),
                label: Text(
                  _isSubmitting ? "Création en cours…" : "Créer le sous-groupe",
                  style: const TextStyle(
                    fontSize: 15,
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
    required String label,
    required String hint,
    required IconData icon,
  }) => InputDecoration(
    labelText: label,
    hintText: hint,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
    prefixIcon: Icon(icon),
    filled: true,
    fillColor: Colors.white,
  );
}

// ═══════════════════════════════════════════════════════════════
// Composants internes
// ═══════════════════════════════════════════════════════════════

/// Carte de section avec titre et icône
class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;
  final Widget? trailing;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 8, 0),
            child: Row(
              children: [
                Icon(icon, size: 16, color: Colors.grey.shade600),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                      color: Colors.grey.shade600,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
                if (trailing != null) trailing!,
              ],
            ),
          ),
          const Divider(height: 12, indent: 14, endIndent: 14),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: child,
          ),
        ],
      ),
    );
  }
}

/// Sélecteur d'image de couverture
class _CoverImagePicker extends StatelessWidget {
  final File? image;
  final VoidCallback? onTap;

  const _CoverImagePicker({this.image, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: double.infinity,
              height: 160,
              child: image != null
                  ? Image.file(
                      image!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _placeholder(),
                    )
                  : _placeholder(),
            ),
          ),
          // Overlay bouton caméra
          Positioned(
            bottom: 10,
            right: 10,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(50),
              ),
              child: const Icon(
                Icons.camera_alt,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
          // Label "Image par défaut"
          if (image == null)
            Positioned(
              bottom: 10,
              left: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black45,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  "Image par défaut",
                  style: TextStyle(color: Colors.white70, fontSize: 11),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _placeholder() => Container(
    color: const Color(0xFFE8EDF2),
    child: const Center(
      child: Icon(
        Icons.folder_special_outlined,
        size: 52,
        color: Color(0xFFB0BEC5),
      ),
    ),
  );
}

/// Indice quand aucun fichier n'est sélectionné
class _EmptyFilesHint extends StatelessWidget {
  final VoidCallback? onTap;
  const _EmptyFilesHint({this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
          color: const Color(0xFFF0F4FF),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFFBBCCEE),
            style: BorderStyle.solid,
          ),
        ),
        child: Column(
          children: [
            Icon(
              Icons.upload_file_outlined,
              size: 38,
              color: Colors.blueGrey.shade300,
            ),
            const SizedBox(height: 8),
            Text(
              "Appuyez pour sélectionner des fichiers",
              style: TextStyle(color: Colors.blueGrey.shade400, fontSize: 13),
            ),
            const SizedBox(height: 2),
            Text(
              "PDF, images, documents…",
              style: TextStyle(color: Colors.blueGrey.shade300, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

/// Liste des fichiers sélectionnés avec prévisualisation
class _FileList extends StatelessWidget {
  final List<SelectedFile> files;
  final void Function(int index)? onRemove;

  const _FileList({required this.files, this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(files.length, (i) {
        final f = files[i];
        return _FileItem(
          file: f,
          onRemove: onRemove != null ? () => onRemove!(i) : null,
        );
      }),
    );
  }
}


/// Tuile pour un fichier individuel
class _FileItem extends StatelessWidget {
  final SelectedFile file;
  final VoidCallback? onRemove;

  const _FileItem({required this.file, this.onRemove});

  // ── Couleur selon l'extension ─────────────────────────────
  Color _extColor(String ext) {
    switch (ext.toLowerCase()) {
      case 'pdf':
        return const Color(0xFFE53935);
      case 'doc':
      case 'docx':
        return const Color(0xFF1565C0);
      case 'xls':
      case 'xlsx':
        return const Color(0xFF2E7D32);
      case 'ppt':
      case 'pptx':
        return const Color(0xFFE65100);
      case 'zip':
      case 'rar':
      case '7z':
        return const Color(0xFF6A1B9A);
      case 'mp4':
      case 'mkv':
      case 'avi':
        return const Color(0xFF00838F);
      case 'mp3':
      case 'wav':
        return const Color(0xFF00695C);
      default:
        return Colors.grey.shade600;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isImg = file.isImage;
    final color = _extColor(file.extension);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FB),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          // ── Miniature ou icône extension ─────────────────
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(10),
              bottomLeft: Radius.circular(10),
            ),
            child: SizedBox(
              width: 56,
              height: 56,
              child: isImg
                  ? Image.file(
                      File(file.path),
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _extBadge(color),
                    )
                  : _extBadge(color),
            ),
          ),

          // ── Nom + taille ─────────────────────────────────
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    file.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      // Badge extension
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.10),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: color.withOpacity(0.3)),
                        ),
                        child: Text(
                          file.extension.toUpperCase(),
                          style: TextStyle(
                            color: color,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        file.readableSize,
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // ── Bouton supprimer ─────────────────────────────
          if (onRemove != null)
            IconButton(
              onPressed: onRemove,
              tooltip: "Retirer",
              icon: Icon(Icons.close, size: 18, color: Colors.red.shade300),
            ),
        ],
      ),
    );
  }

  Widget _extBadge(Color color) => Container(
    color: color.withOpacity(0.10),
    child: Center(
      child: Text(
        file.extension.isEmpty ? '?' : file.extension.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
  );
}
