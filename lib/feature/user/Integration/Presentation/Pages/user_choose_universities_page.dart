// ═══════════════════════════════════════════════════════════════════
// PAGE 1 — Sélection de l'université
// Modifications :
//   • Toujours liste scrollable (suppression du choix dropdown/liste)
//   • Bouton « Précédent » supprimé
// ═══════════════════════════════════════════════════════════════════
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:sgcp/feature/user/Integration/Domaine/Repositories/integration_repositories.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/model/faculter_model_integretion.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/model/universite_model_integration.dart';

class UserChooseUniversitiesPage extends StatefulWidget {
  final Function(List<FaculterModelIntegretion> faculters, Map<String, Object?>)
      onAction;
  final Map<String, Object?> configurations;
  final List<UniversiteModelIntegration> universites;
  final FaculterRepositories faculterRepositories;

  const UserChooseUniversitiesPage({
    super.key,
    required this.onAction,
    required this.universites,
    required this.configurations,
    required this.faculterRepositories,
  });

  @override
  State<UserChooseUniversitiesPage> createState() =>
      _UserChooseUniversitiesPageState();
}

class _UserChooseUniversitiesPageState
    extends State<UserChooseUniversitiesPage> {
  UniversiteModelIntegration? selectedUniversity;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      body: Stack(
        children: [
          // ── Background gradient ──────────────────────────────
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [colors.surface, colors.secondary, colors.primary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          // ── Contenu centré ───────────────────────────────────
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset(
                    'assets/images/logos/logo2.svg',
                    width: 200,
                    height: 200,
                  ),

                  const SizedBox(height: 30),

                  // ── Carte flottante ──────────────────────────
                  Container(
                    width: 320,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          "Veuillez sélectionner l'université",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 25),

                        // Toujours liste scrollable
                        widget.universites.isEmpty
                            ? _buildEmpty(theme)
                            : _buildListeScrollable(theme, colors),

                        const SizedBox(height: 30),

                        // ── Bouton Suivant uniquement (pas de Précédent) ──
                        Align(
                          alignment: Alignment.centerRight,
                          child: ElevatedButton(
                            onPressed: selectedUniversity == null ? null : _onSuivant,
                            style: ElevatedButton.styleFrom(
                              disabledBackgroundColor: colors.primary.withOpacity(0.3),
                              disabledForegroundColor: colors.onPrimary.withOpacity(0.5),
                            ),
                            child: const Text("Suivant"),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Icon(
            Icons.school_outlined,
            size: 48,
            color: theme.colorScheme.onSurface.withOpacity(0.3),
          ),
          const SizedBox(height: 12),
          Text(
            "Aucune université enregistrée\npour le moment.",
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListeScrollable(ThemeData theme, ColorScheme colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "${widget.universites.length} université(s) disponible(s)",
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurface.withOpacity(0.5),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 220,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: colors.outline.withOpacity(0.3)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: ListView.separated(
              itemCount: widget.universites.length,
              separatorBuilder: (_, __) =>
                  Divider(height: 1, color: colors.outline.withOpacity(0.2)),
              itemBuilder: (context, index) {
                final uni = widget.universites[index];
                final isSelected = selectedUniversity?.id == uni.id;
                return InkWell(
                  onTap: () => setState(() => selectedUniversity = uni),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    color: isSelected
                        ? colors.primary.withOpacity(0.12)
                        : Colors.transparent,
                    child: Row(
                      children: [
                        Icon(
                          isSelected
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                          size: 20,
                          color: isSelected
                              ? colors.primary
                              : colors.onSurface.withOpacity(0.4),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            uni.nom,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color:
                                  isSelected ? colors.primary : colors.onSurface,
                            ),
                          ),
                        ),
                        if (isSelected)
                          Icon(Icons.check_circle,
                              size: 18, color: colors.primary),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        if (selectedUniversity != null) ...[
          const SizedBox(height: 10),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: colors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(Icons.school, size: 16, color: colors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    selectedUniversity!.nom,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _onSuivant() async {
    if (selectedUniversity == null) return;
    final faculters = await widget.faculterRepositories
        .getAllFaculter(selectedUniversity!.id);
    final config = {
      ...widget.configurations,
      'universite': selectedUniversity!,
    };
    if (!mounted) return;
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => widget.onAction(faculters, config),
      ),
    );
  }
}
