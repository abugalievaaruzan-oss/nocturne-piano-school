import 'package:flutter/material.dart';

/// Горизонтальный список категорий (скроллится — не переполняется).
class CategoryChips extends StatelessWidget {
  const CategoryChips({
    super.key,
    required this.categories,
    required this.selected,
    required this.onSelected,
  });

  final List<String> categories;
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final all = <String?>[null, ...categories];
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: all.length,
        separatorBuilder: (BuildContext context, int index) => const SizedBox(width: 8),
        itemBuilder: (BuildContext context, int i) {
          final value = all[i];
          final isSelected = value == selected;
          final scheme = Theme.of(context).colorScheme;
          return Center(
            child: ChoiceChip(
              label: Text(value ?? 'Все'),
              selected: isSelected,
              showCheckmark: false,
              labelStyle: TextStyle(
                color: isSelected ? scheme.onPrimary : scheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
              onSelected: (_) => onSelected(value),
            ),
          );
        },
      ),
    );
  }
}
