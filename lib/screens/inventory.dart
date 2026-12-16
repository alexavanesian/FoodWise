import 'package:flutter/material.dart';

import '../localization/strings.dart';
import '../models/food.dart';
import '../widgets/common.dart';

class Inventory extends StatefulWidget {
  final List<Food> foods;
  final ValueChanged<Food> open;
  final VoidCallback add;
  const Inventory(this.foods, this.open, this.add, {super.key});
  @override
  State<Inventory> createState() => _InventoryState();
}

class _InventoryState extends State<Inventory> {
  String query = '', filter = 'all';
  @override
  Widget build(BuildContext context) {
    final foods = widget.foods;
    final found = foods.where((food) => food.matches(query, filter));
    final t = context.t;
    return ListView(
      padding: padding,
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        TextField(
          onChanged: (text) => setState(() => query = text),
          decoration: InputDecoration(
            hintText: t('search'),
            prefixIcon: const Icon(Icons.search),
          ),
        ),
        gap,
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            for (final key in ['all', ...categories])
              ChoiceChip(
                showCheckmark: false,
                selected: key == filter,
                label: Text(
                  '${t(key)} (${foods.where((f) => f.matches("", key)).length})',
                ),
                onSelected: (_) => setState(() => filter = key),
              ),
          ],
        ),
        gap,
        Heading(t(filter == 'all' ? 'allFood' : filter)),
        if (found.isEmpty) Notice(t(foods.isEmpty ? 'empty' : 'noMatch')),
        for (final food in found) FoodTile(food, () => widget.open(food)),
        gap,
        AddButton(widget.add),
      ],
    );
  }
}
