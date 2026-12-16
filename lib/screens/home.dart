import 'package:flutter/material.dart';

import '../localization/strings.dart';
import '../models/food.dart';
import '../widgets/common.dart';

class Home extends StatelessWidget {
  final List<Food> foods;
  final ValueChanged<Food> open;
  final VoidCallback add;
  const Home(this.foods, this.open, this.add, {super.key});
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final soon = foods.where((food) => food.days <= 3);
    return ListView(
      padding: padding,
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        Panel(
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Heading(t('total')),
                    Text(
                      '${foods.length}',
                      style: Theme.of(context).textTheme.displayMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(t('stored')),
                  ],
                ),
              ),
              Icon(
                Icons.kitchen_outlined,
                size: 68,
                color: Theme.of(context).colorScheme.primary,
              ),
            ],
          ),
          color: Theme.of(context).colorScheme.primaryContainer,
        ),
        gap,
        AddButton(add),
        gap,
        const Divider(),
        gap,
        Row(
          children: [
            Expanded(child: Heading(t('soon'))),
            Text(t('days')),
          ],
        ),
        if (soon.isEmpty) Notice(t(foods.isEmpty ? 'empty' : 'noneSoon')),
        for (final food in soon) FoodTile(food, () => open(food), home: true),
      ],
    );
  }
}
