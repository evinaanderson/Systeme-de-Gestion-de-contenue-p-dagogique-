// ============================================================
// file_widget.dart — SGCP v4
// Améliorations :
//   - Bouton like Stateful : mise à jour visuelle immédiate sans rebuild parent
//   - Animation du cœur (scale) au tap
//   - Couleur du cœur : rouge si liké, gris sinon
// ============================================================

import 'package:flutter/material.dart';
import 'package:sgcp/feature/user/Core/Service/file_get_icons_service.dart';
import 'package:sgcp/feature/user/Home/files/Application/usecase/usecase_data_file.dart';
import 'package:sgcp/feature/user/Home/files/Domain/Entite/file_entiter.dart';

class FileWidget extends StatefulWidget {
  final FileEntite     file;
  final UsecaseDataFile usecaseDataFile;
  final VoidCallback?  onTap;

  const FileWidget({
    super.key,
    required this.file,
    required this.usecaseDataFile,
    this.onTap,
  });

  @override
  State<FileWidget> createState() => _FileWidgetState();
}

class _FileWidgetState extends State<FileWidget>
    with SingleTickerProviderStateMixin {

  late bool _isLiked;
  late AnimationController _likeAnim;
  late Animation<double>   _scaleAnim;

  @override
  void initState() {
    super.initState();
    _isLiked  = widget.file.getIsLike();
    _likeAnim = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 180),
      lowerBound: 0.7,
      upperBound: 1.0,
      value: 1.0,
    );
    _scaleAnim = _likeAnim;
  }

  @override
  void dispose() {
    _likeAnim.dispose();
    super.dispose();
  }

  // ── Like / Délike ─────────────────────────────────────────
  Future<void> _toggleLike() async {
    // Animation rebond
    await _likeAnim.reverse();
    await _likeAnim.forward();

    setState(() => _isLiked = !_isLiked);

    // Mettre à jour l'état de l'entité ET persister en BDD
    widget.usecaseDataFile.likeFile(widget.file);
  }

  @override
  Widget build(BuildContext context) {
    final type = getFileType(widget.file.getPath());

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),

        // ── Icône type de fichier ─────────────────────────
        leading: CircleAvatar(
          radius: 22,
          backgroundColor: getFileColor(type).withOpacity(0.12),
          child: Icon(getFileIcon(type), color: getFileColor(type), size: 22),
        ),

        // ── Titre ─────────────────────────────────────────
        title: Text(
          widget.file.getTitre(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),

        // ── Sous-titre ────────────────────────────────────
        subtitle: Text(
          widget.file.getSection(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
        ),

        // ── Actions ───────────────────────────────────────
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [

            // Bouton Like avec animation
            ScaleTransition(
              scale: _scaleAnim,
              child: IconButton(
                tooltip: _isLiked ? "Retirer des favoris" : "Ajouter aux favoris",
                onPressed: _toggleLike,
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  transitionBuilder: (child, anim) =>
                      ScaleTransition(scale: anim, child: child),
                  child: Icon(
                    _isLiked ? Icons.favorite : Icons.favorite_border,
                    key:   ValueKey(_isLiked),
                    color: _isLiked ? Colors.red : Colors.grey.shade400,
                    size:  22,
                  ),
                ),
              ),
            ),

            // Menu contextuel
            PopupMenuButton<String>(
              onSelected: (value) {
                switch (value) {
                  case 'open':
                    widget.usecaseDataFile.openFile(widget.file);
                    break;
                  case 'export':
                    widget.usecaseDataFile.exportFile(widget.file);
                    break;
                  case 'edit':
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => widget.usecaseDataFile.goToModifier(widget.file),
                      ),
                    );
                    break;
                  case 'delete':
                    _confirmDelete(context);
                    break;
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'open',   child: _MenuRow(Icons.file_open,    Colors.green,  'Ouvrir')),
                PopupMenuItem(value: 'export', child: _MenuRow(Icons.upload_file,  Colors.orange, 'Exporter')),
                PopupMenuItem(value: 'edit',   child: _MenuRow(Icons.edit,         Colors.blue,   'Modifier')),
                PopupMenuItem(value: 'delete', child: _MenuRow(Icons.delete,       Colors.red,    'Supprimer')),
              ],
            ),
          ],
        ),

        onTap: () {
          widget.usecaseDataFile.openFile(widget.file);
          widget.onTap?.call();
        },
      ),
    );
  }

  // ── Confirmation suppression ──────────────────────────────
  Future<void> _confirmDelete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Supprimer le fichier ?"),
        content: Text("« ${widget.file.getTitre()} » sera définitivement supprimé."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Annuler")),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Supprimer", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (ok == true) widget.usecaseDataFile.deleteFile(widget.file);
  }
}

// ── Widget helper pour les items du menu ──────────────────
class _MenuRow extends StatelessWidget {
  final IconData icon;
  final Color    color;
  final String   label;

  const _MenuRow(this.icon, this.color, this.label);

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, color: color, size: 20),
      const SizedBox(width: 8),
      Text(label),
    ],
  );
}
