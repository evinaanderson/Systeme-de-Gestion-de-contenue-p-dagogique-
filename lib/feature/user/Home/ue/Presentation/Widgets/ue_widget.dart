import 'dart:io';
import 'package:flutter/material.dart';
import 'package:sgcp/feature/user/Home/ue/Application/usecase/usecase_ue.dart';
import 'package:sgcp/feature/user/Home/ue/Domain/entite/ue_entite.dart';

class UeWidget extends StatefulWidget {
  final UeEntite ue;
  final UsecaseUe usecaseUe;
  final VoidCallback? onTap;

  const UeWidget({
    super.key,
    required this.ue,
    required this.usecaseUe,
    required this.onTap,
  });

  @override
  State<UeWidget> createState() => _UeWidgetState();
}

class _UeWidgetState extends State<UeWidget> {
  bool _isRefreshing = false;

  // ── Couleur et icône selon le type de module ──────────────
  Color _moduleColor(String libelle) {
    switch (libelle.toLowerCase()) {
      case 'fondamentale':
        return const Color(0xFF1565C0); // bleu foncé
      case 'optionnel':
        return const Color(0xFF2E7D32); // vert
      case 'complémentaire':
      case 'complementaire':
        return const Color(0xFF6A1B9A); // violet
      default:
        return Colors.grey.shade600;
    }
  }

  // ── Image : locale si disponible, sinon asset ─────────────
  Widget _buildImage() {
    if (widget.ue.hasLocalImage) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.file(
          File(widget.ue.localImagePath!),
          width: 56,
          height: 56,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _defaultImage(),
        ),
      );
    }
    return _defaultImage();
  }

  Widget _defaultImage() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.asset(
        'assets/images/default/Etudiant/defaultUe/Ue.jpeg',
        width: 56,
        height: 56,
        fit: BoxFit.cover,
      ),
    );
  }

  // ── Mise à niveau ─────────────────────────────────────────
  Future<void> _onRefresh() async {
    if (_isRefreshing) return;
    setState(() => _isRefreshing = true);

    try {
      final hasUpdate = await widget.usecaseUe.refreshUe(widget.ue);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            hasUpdate
                ? "Mise à niveau terminée pour ${widget.ue.codeUe} ✅"
                : "${widget.ue.codeUe} est déjà à jour.",
          ),
          duration: const Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Erreur mise à niveau : $e"),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _isRefreshing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ue         = widget.ue;
    final moduleColor = _moduleColor(ue.moduleLibelle);

    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── IMAGE ────────────────────────────────────
              _buildImage(),

              const SizedBox(width: 12),

              // ── TEXTE ────────────────────────────────────
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Code + Nom
                    Text(
                      "${ue.codeUe}: ${ue.nomUe}",
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 4),

                    // Description
                    Text(
                      ue.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),

                    const SizedBox(height: 6),

                    // Badge module + crédits
                    if (ue.moduleLibelle.isNotEmpty)
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: moduleColor.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: moduleColor.withOpacity(0.4),
                              ),
                            ),
                            child: Text(
                              ue.moduleLibelle,
                              style: TextStyle(
                                color: moduleColor,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          if (ue.moduleCredit > 0)
                            Text(
                              "${ue.moduleCredit} crédits",
                              style: TextStyle(
                                color: Colors.grey.shade500,
                                fontSize: 10,
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
              ),

              // ── BOUTONS ──────────────────────────────────
              Column(
                children: [
                  // Bouton exporter
                  IconButton(
                    tooltip: "Exporter",
                    onPressed: () =>
                        widget.usecaseUe.exporterUe(widget.ue, context),
                    icon: const Icon(
                      Icons.file_upload_outlined,
                      // Icons.star,
                      color: Color(0xFFD3C010),
                    ),
                  ),

                  // Bouton mise à niveau
                  _isRefreshing
                      ? const Padding(
                          padding: EdgeInsets.all(10),
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : IconButton(
                          tooltip: "Mise à niveau",
                          onPressed: _onRefresh,
                          icon: Icon(
                            Icons.cloud_sync_outlined,
                            color: Colors.blueGrey.shade400,
                          ),
                        ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
