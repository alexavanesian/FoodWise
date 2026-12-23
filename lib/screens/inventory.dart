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
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            DropdownButton<String>(
              style: Theme.of(context).textTheme.bodyMedium,
              value: filter,
              items: [
                for (final key in ['all', ...categories])
                  DropdownMenuItem(
                    value: key,
                    child: Text(
                      '${t(key)} (${foods.where((f) => f.matches("", key)).length})',
                    ),
                  ),
              ],
              onChanged: (key) {
                if (key != null) setState(() => filter = key);
              },
            ),
            AddButton(widget.add),
          ],
        ),
        const Divider(),
        if (found.isEmpty) Notice(t(foods.isEmpty ? 'empty' : 'noMatch')),
        for (final food in found) FoodTile(food, () => widget.open(food)),
      ],
    );
  }
}
