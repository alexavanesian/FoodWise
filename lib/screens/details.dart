import 'package:flutter/material.dart';

import '../localization/strings.dart';
import '../models/food.dart';
import '../database/database_helper.dart';
import '../database/food_store.dart';
import '../widgets/common.dart';
import 'food_form.dart';

class Details extends StatefulWidget {
  final Food food;
  final VoidCallback changed;
  final FoodStore? store;
  const Details(this.food, this.changed, {this.store, super.key});
  @override
  State<Details> createState() => _DetailsState();
}

class _DetailsState extends State<Details> {
  late Food food = widget.food;
  bool busy = false;
  Future<void> edit() async {
    final updated = await Navigator.push<Food>(
      context,
      MaterialPageRoute(
        builder: (_) => FoodForm(food: food, store: widget.store),
      ),
    );
    if (!mounted || updated == null) return;
    setState(() => food = updated);
    widget.changed();
  }

  Future<void> finish(String action) async {
    if (action == 'delete' &&
        !await confirm(context, context.t('confirm'), food.name)) {
      return;
    }
    if (!mounted) return;
    setState(() => busy = true);
    try {
      final db = widget.store ?? DatabaseHelper.instance;
      final count = action == 'delete'
          ? await db.deleteFood(food.id!)
          : await db.markFood(food.id!, action);
      if (mounted && count == 0) message(context, context.t('missing'));
      if (!mounted) return;
      widget.changed();
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => busy = false);
      message(context, context.t('database'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final date = MaterialLocalizations.of(context).formatMediumDate;
    final fields = {
      'quantity': t.amount(food),
      'storage': t(food.category),
      'added': date(food.added),
      'expires': date(food.expires),
      if (food.price case final num price) 'cost': t.money(price),
    };
    return PopScope(
      canPop: !busy,
      child: Scaffold(
        appBar: AppBar(title: Text(t('details'))),
        body: SafeArea(
          child: ListView(
            padding: padding,
            children: [
              Text(food.name, style: Theme.of(context).textTheme.headlineSmall),
              Align(
                alignment: Alignment.centerLeft,
                child: ExpiryText(food.days),
              ),
              const Divider(height: 32),
              for (final entry in fields.entries)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Expanded(child: Text(t(entry.key))),
                      Expanded(
                        child: Text(entry.value, textAlign: TextAlign.end),
                      ),
                    ],
                  ),
                ),
              gap,
              if (busy) const LinearProgressIndicator(),
              TextButton(onPressed: busy ? null : edit, child: Text(t('edit'))),
              FilledButton.icon(
                onPressed: busy ? null : () => finish('used'),
                icon: const Icon(Icons.check),
                label: Text(t('usedAction')),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: busy ? null : () => finish('wasted'),
                child: Text(t('wastedAction')),
              ),
              TextButton.icon(
                onPressed: busy ? null : () => finish('delete'),
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
                icon: const Icon(Icons.delete_outline),
                label: Text(t('remove')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
