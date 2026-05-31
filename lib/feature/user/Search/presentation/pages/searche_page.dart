import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sgcp/feature/user/Search/Application/controller/search_controller.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {

  final TextEditingController textController = TextEditingController();

  String selectedCategory = "Tout";
  String selectedType = "Tout";
  String selectedDate = "Tout";

  final categories = [
    "Tout",
    "UE",
    "Cours",
    "Travaux Pratique",
    "Control Coontinue",
    "Section Normal",
    "Section Rattrapage",
    "Rapport de stage",
    "Groupe",
    "Fichiers",
    "Favoris",
    "Récent"
  ];

  final types = [
    "Tout",
    "Docs",
    "Audio",
    "Images",
    "Vidéo",
    "Archives",
    "Autres"
  ];

  final dates = [
    "Tout",
    "Cette année",
    "L'an dernier",
    "3 ans",
    "5 ans"
  ];

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<SearchControllerApp>().init();
    });
    textController.addListener(() {
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SearchControllerApp>();

    return Scaffold(
      // backgroundColor: Colors.grey[100],

      body: Column(
        children: [

          // APPBAR CUSTOM PROPRE
          buildAppBar(controller),

          //  FILTRES HORIZONTAUX SCROLLABLES
          buildFilters(),

          // CONTENU
          Expanded(child: buildContent(controller)),
        ],
      ),
    );
  }

  // =========================================================
  // 🔍 APPBAR PROPRE (VISIBLE 100%)
  // =========================================================
  Widget buildAppBar(SearchControllerApp controller) {

    return SafeArea(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: Offset(0, 2),
            )
          ],
        ),
        child: Row(
          children: [

            IconButton(
              icon: Icon(Icons.arrow_back),
              onPressed: () {
                Navigator.pop(context);
              },
            ),

            const SizedBox(width: 10),

            Expanded(
              child: Container(
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Row(
                  children: [

                    const Icon(Icons.search, size: 18),

                    const SizedBox(width: 8),

                    Expanded(
                      child: TextField(
                        controller: textController,
                        onChanged: controller.search,
                        onSubmitted: controller.addToHistory,
                        decoration: const InputDecoration(
                          hintText: "Rechercher...",
                          border: InputBorder.none,
                        ),
                      ),
                    ),

                    if (textController.text.isNotEmpty)
                      GestureDetector(
                        onTap: () {
                          textController.clear();
                          controller.suggestions.clear();
                          controller.notifyListeners();
                        },
                        child: const Icon(Icons.close, size: 18),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // 🎛️ FILTRES HORIZONTAUX (FIXÉ + SCROLL)
  // =========================================================
  Widget buildFilters() {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        children: [

          buildFilter("Catégorie", categories, selectedCategory, (v) {
            setState(() => selectedCategory = v!);
          }),

          const SizedBox(width: 10),

          buildFilter("Type", types, selectedType, (v) {
            setState(() => selectedType = v!);
          }),

          const SizedBox(width: 10),

          buildFilter("Date", dates, selectedDate, (v) {
            setState(() => selectedDate = v!);
          }),
        ],
      ),
    );
  }

  // =========================================================
  // 🧩 FILTER CHIP STYLE PRO
  // =========================================================
  Widget buildFilter(
    String label,
    List<String> items,
    String value,
    Function(String?) onChanged,
  ) {
  final theme = Theme.of(context);
  final colors = theme.colorScheme;
    return Row(
      children: [

        Text(
          "$label:",
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),

        const SizedBox(width: 6),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: colors.secondary,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colors.primary),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              icon: const Icon(Icons.keyboard_arrow_down, size: 18),
              items: items.map((e) {
                return DropdownMenuItem(
                  value: e,
                  child: Text(e, style: const TextStyle(fontSize: 12)),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  // =========================================================
  // 📄 CONTENU
  // =========================================================
  Widget buildContent(SearchControllerApp controller) {

    if (controller.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.suggestions.isNotEmpty) {
      return ListView.builder(
        itemCount: controller.suggestions.length,
        itemBuilder: (context, index) {
          final item = controller.suggestions[index];

          return ListTile(
            leading: IconButton(
              onPressed: () => const {

              },
              icon:const Icon(Icons.search),
            ),
            title: Text(item),
            onTap: () => controller.addToHistory(item),
          );
        },
      );
    }

    return ListView(
      children: [

        if (controller.history.isNotEmpty)
          const Padding(
            padding: EdgeInsets.all(10),
            child: Text(
              "Historique",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),

        ...controller.history.map((e) => ListTile(
              leading: const Icon(Icons.history),
              title: Text(e),
            ))
      ],
    );
  }
}
