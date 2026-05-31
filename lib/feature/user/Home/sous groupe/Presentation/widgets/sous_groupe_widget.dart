// ============================================================
// sous_groupe_widget.dart — SGCP v2
// Affiche un sous-groupe avec :
//   - Image locale (chemin absolu) ou asset par défaut
//   - Libellé + description
//   - Menu : Ouvrir / Modifier / Exporter / Supprimer
// ============================================================

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:sgcp/feature/user/Home/groupe/Application/usecase/usecase_groupe.dart';
import 'package:sgcp/feature/user/Home/sous%20groupe/Domain/Entite/sous_groupe_entiter.dart';

class SousGroupeWidget extends StatelessWidget {
  final SousGroupeEntiter sousGroupe;
  final UsecaseGroupe     usecaseGroupe;
  /// Appelé quand l'utilisateur tape sur le widget (ouvre la page des fichiers)
  final VoidCallback?     onTap;
  /// Appelé après une action qui modifie les données (update/delete)
  /// → le parent doit rafraîchir sa liste
  final VoidCallback?     onRefresh;

  const SousGroupeWidget({
    super.key,
    required this.sousGroupe,
    required this.usecaseGroupe,
    this.onTap,
    this.onRefresh,
  });

  // ── Image : chemin absolu ou asset ──────────────────────
  Widget _buildImage(String imagePath) {
    const double size = 52;
    const radius = BorderRadius.all(Radius.circular(10));

    if (imagePath.startsWith('/') || imagePath.startsWith('file://')) {
      final file = imagePath.startsWith('file://')
          ? File(imagePath.replaceFirst('file://', ''))
          : File(imagePath);
      return ClipRRect(
        borderRadius: radius,
        child: Image.file(
          file,
          width:  size,
          height: size,
          fit:    BoxFit.cover,
          errorBuilder: (_, __, ___) => _defaultImage(size, radius),
        ),
      );
    }

    return ClipRRect(
      borderRadius: radius,
      child: Image.asset(
        imagePath.isNotEmpty
            ? imagePath
            : 'assets/images/default/Etudiant/DefaultGroupe/Groupe.jpeg',
        width:  size,
        height: size,
        fit:    BoxFit.cover,
        errorBuilder: (_, __, ___) => _defaultImage(size, radius),
      ),
    );
  }

  Widget _defaultImage(double size, BorderRadius radius) => ClipRRect(
    borderRadius: radius,
    child: Image.asset(
      'assets/images/default/Etudiant/DefaultGroupe/Groupe.jpeg',
      width:  size,
      height: size,
      fit:    BoxFit.cover,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // ── Image ──────────────────────────────────
              _buildImage(sousGroupe.image),
              const SizedBox(width: 12),

              // ── Texte ──────────────────────────────────
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sousGroupe.libelle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (sousGroupe.description.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        sousGroupe.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),

              // ── Menu ───────────────────────────────────
              PopupMenuButton<String>(
                onSelected: (value) => _onMenuSelected(value, context),
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'modifier',
                    child: _MenuRow(Icons.edit_outlined, Colors.blue, 'Modifier'),
                  ),
                  PopupMenuItem(
                    value: 'export',
                    child: _MenuRow(Icons.upload_outlined, Colors.orange, 'Exporter'),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: _MenuRow(Icons.delete_outline, Colors.red, 'Supprimer'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _onMenuSelected(String value, BuildContext context) async {
    switch (value) {
      case 'modifier':
        // Ouvre le formulaire de modification avec les valeurs courantes
        final result = await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (_) =>
                usecaseGroupe.goToUpdateSousGroupePage(sousGroupe),
          ),
        );
        if (result == true) onRefresh?.call();
        break;

      case 'export':
        await usecaseGroupe.exporterSousGroupe(sousGroupe, context);
        break;

      case 'delete':
        await usecaseGroupe.deleteSousGroupe(sousGroupe, context);
        onRefresh?.call();
        break;
    }
  }
}

// ── Helper ligne de menu ──────────────────────────────────
class _MenuRow extends StatelessWidget {
  final IconData icon;
  final Color    color;
  final String   label;
  const _MenuRow(this.icon, this.color, this.label);

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, color: color, size: 18),
      const SizedBox(width: 8),
      Text(label),
    ],
  );
}
