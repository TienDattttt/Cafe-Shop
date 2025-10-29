import 'package:flutter/material.dart';
import '../../../data/models/category.dart';

class CategoryFilter extends StatelessWidget {
  final List<Category> categories;
  final int selectedId;
  final ValueChanged<int> onChanged;

  const CategoryFilter({
    super.key,
    required this.categories,
    required this.selectedId,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          ChoiceChip(
            label: const Text('Tất cả'),
            selected: selectedId == 0,
            onSelected: (_) => onChanged(0),
          ),
          const SizedBox(width: 8),
          ...categories.map((cat) => Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(cat.name),
              selected: selectedId == cat.id,
              onSelected: (_) => onChanged(cat.id),
            ),
          )),
        ],
      ),
    );
  }
}
