import 'package:flutter/material.dart';

class SectionedBody extends StatelessWidget {
  final List<BodySection> sections;

  const SectionedBody({
    super.key,
    required this.sections,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 80),
      itemCount: sections.length,
      itemBuilder: (context, index) {
        final section = sections[index];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// 📌 TITRE SECTION
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              color: Colors.grey.shade200,
              child: Text(
                section.title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),

            /// 📄 CONTENU SECTION
            ...section.children,
          ],
        );
      },
    );
  }
}

class BodySection {
  final String title;
  final List<Widget> children;

  BodySection({
    required this.title,
    required this.children,
  });
}

