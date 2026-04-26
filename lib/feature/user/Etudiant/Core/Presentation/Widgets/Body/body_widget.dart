import 'package:flutter/material.dart';

class BodyWidget {
  static Widget listWidget<T>({
    required List<T> items,
    required Widget Function(BuildContext context, T item) builder,
    EdgeInsets padding = const EdgeInsets.symmetric(vertical: 8),
  }) {
    return ListView.builder(
      padding: padding,
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return builder(context, item);
      },
    );
  }
}
