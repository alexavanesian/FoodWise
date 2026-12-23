import 'package:flutter/material.dart';

import '../localization/strings.dart';
import '../models/food.dart';

const padding = EdgeInsets.fromLTRB(16, 12, 16, 28);
const gap = SizedBox(height: 16);
void message(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

Future<bool> confirm(BuildContext context, String title, String body) async {
  final t = context.t;
  return await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(t('cancel')),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(ctx).colorScheme.error,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(t('delete')),
            ),
          ],
        ),
      ) ??
      false;
}

class Heading extends StatelessWidget {
  final String text;
  const Heading(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Theme.of(
      context,
    ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
  );
}

class Notice extends StatelessWidget {
  final String text;
  final VoidCallback? retry;
  const Notice(this.text, {super.key, this.retry});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(text, textAlign: TextAlign.center),
        if (retry != null)
          TextButton(onPressed: retry, child: Text(context.t('retry'))),
      ],
    ),
  );
}

class FoodTile extends StatelessWidget {
  final Food food;
  final VoidCallback open;
  const FoodTile(this.food, this.open, {super.key});

  @override
  Widget build(BuildContext context) {
    final date = MaterialLocalizations.of(
      context,
    ).formatMediumDate(food.expires);
    final small = Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    return Column(
      children: [
        InkWell(
          onTap: open,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        food.name,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(context.t.amount(food), style: small),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      ExpiryText(food.days),
                      Text(date, style: small, textAlign: TextAlign.end),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }
}

class AddButton extends StatelessWidget {
  final VoidCallback add;
  const AddButton(this.add, {super.key});
  @override
  Widget build(BuildContext context) => FilledButton.icon(
    onPressed: add,
    style: FilledButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 12),
    ),
    icon: const Icon(Icons.add),
    label: Text(context.t('add')),
  );
}

class ExpiryText extends StatelessWidget {
  final int days;
  const ExpiryText(this.days, {super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Text(
      context.t.timing(days),
      textAlign: TextAlign.end,
      style: TextStyle(
        color: days < 0
            ? colors.error
            : days == 0
            ? colors.primary
            : colors.onSurface,
        fontWeight: days <= 0 ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }
}
