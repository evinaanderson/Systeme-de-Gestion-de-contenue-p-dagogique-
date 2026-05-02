import 'package:flutter/material.dart';
import 'package:sgcp/feature/user/Search/presentation/pages/searche_page.dart';

class MyAppBar extends StatelessWidget implements PreferredSizeWidget {
  final int selectedIndex;
  final Function(int) onTabChanged;
  final List<String> labels;
  final List<IconData> icons;

  const MyAppBar({
    super.key,
    required this.selectedIndex,
    required this.onTabChanged,
    required this.labels,
    required this.icons,
  });

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      // backgroundColor: Colors.green,
      automaticallyImplyLeading: true,
      leading: null,
      title: SizedBox(
        width: MediaQuery.of(context).size.width * 0.70,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(icons.length, (i) {
              final isSelected = selectedIndex == i;
              return InkWell(
                onTap: () => onTabChanged(i),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.white.withOpacity(0.2)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Icon(icons[i], color: Colors.white),
                      if (isSelected) ...[
                        const SizedBox(width: 6),
                        Text(
                          labels[i],
                          style: const TextStyle(color: Colors.white, fontSize: 13),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
      actions: [
        SizedBox(
          width: MediaQuery.of(context).size.width * 0.15,
          child: IconButton(
            onPressed: () {
              Navigator.push(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (_, __, ___) => SearchPage(),
                  ),
                );
            },
            icon: const Icon(Icons.search),
          ),
        )
      ],
    );
  }
}
