import 'package:flutter/material.dart';
import 'package:sgcp/feature/user/Etudiant/Home/groupe/Application/usecase/usecase_groupe.dart';
import 'package:sgcp/feature/user/Etudiant/Home/groupe/Domain/Entite/groupes_entiter.dart';

class GroupeWidget extends StatefulWidget {
  final GroupesEntiter groupe;
  final UsecaseGroupe usecaseGroupe;
  final VoidCallback? onTap;

  const GroupeWidget({
    super.key,
    required this.groupe,
    required this.usecaseGroupe,
    this.onTap,
  });
  @override
  _GroupeWidgetState createState() => _GroupeWidgetState();
}

class _GroupeWidgetState extends State<GroupeWidget> {
  @override
  Widget build(BuildContext context) {
    return (Card(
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
              // IMAGE
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(
                  widget.groupe.getImage(),
                  width: 50,
                  height: 50,
                  fit: BoxFit.cover,
                ),
              ),

              const SizedBox(width: 12),

              // TEXTE
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        Text(
                          widget.groupe.getTitre(),
                          maxLines: 2,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.groupe.getDescription(),
                          maxLines: 2,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),

                      ],
                    ),
                    const SizedBox(height: 8),
                      // 🔥 Badge nombre
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          widget.groupe.getNombreSousGroupe().toString(),
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                  ],
                ),
              ),
              // MENU
              PopupMenuButton<String>(
                onSelected: (value) async {
                  if (value == 'edit') {
                    widget.usecaseGroupe.goToUpdateGroupePage(widget.groupe);
                  } else if (value == 'expoter') {
                    widget.usecaseGroupe.exporterGroupe(widget.groupe, context);
                  } else if (value == 'delete') {
                    widget.usecaseGroupe.deleteGroupe(widget.groupe, context, (){});
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'expoter',
                    child: Row(
                      children: [
                        Icon(
                          Icons.file_upload,
                          color: Color.fromARGB(255, 211, 192, 16),
                        ),
                        SizedBox(width: 8),
                        Text('Exporter'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit, color: Colors.blue),
                        SizedBox(width: 8),
                        Text('Modifier'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Supprimer'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ));
  }
}
