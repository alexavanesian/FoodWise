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
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [Text('${t("total")}: ${foods.length}'), AddButton(add)],
        ),
        gap,
        Row(
          children: [
            Expanded(child: Heading(t('soon'))),
            Text(t('days')),
          ],
        ),
        const Divider(),
        if (soon.isEmpty) Notice(t(foods.isEmpty ? 'empty' : 'noneSoon')),
        for (final food in soon) FoodTile(food, () => open(food)),
      ],
    );
  }
}
