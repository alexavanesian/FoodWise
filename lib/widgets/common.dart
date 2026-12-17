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

class Panel extends StatelessWidget {
  final Widget child;
  final Color? color;
  const Panel(this.child, {super.key, this.color});
  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    elevation: 0,
    color: color ?? Theme.of(context).colorScheme.surfaceContainerLowest,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
    ),
    child: Padding(padding: const EdgeInsets.all(16), child: child),
  );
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
        Icon(
          retry == null ? Icons.eco_outlined : Icons.cloud_off_outlined,
          size: 38,
          color: Theme.of(context).colorScheme.primary,
        ),
        gap,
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
  final bool home;
  const FoodTile(this.food, this.open, {super.key, this.home = false});
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final days = food.days;
    final date = MaterialLocalizations.of(
      context,
    ).formatMediumDate(food.expires);
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Card(
        margin: EdgeInsets.zero,
        elevation: 0,
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: open,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Heading(food.name),
                      const SizedBox(height: 4),
                      Text('${t.amount(food)}  •  $date'),
                      const SizedBox(height: 8),
                      ExpiryBadge(days),
                    ],
                  ),
                ),
                if (home)
                  Text(
                    t('view'),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AddButton extends StatelessWidget {
  final VoidCallback add;
  const AddButton(this.add, {super.key});
  @override
  Widget build(BuildContext context) => FilledButton.icon(
    onPressed: add,
    icon: const Icon(Icons.add),
    label: Text(context.t('add')),
  );
}

class ExpiryBadge extends StatelessWidget {
  const ExpiryBadge(this.days, {super.key});
  final int days;
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final (icon, ink) = switch (days) {
      < 0 => (Icons.error_outline, Theme.of(context).colorScheme.error),
      0 => (
        Icons.timer_outlined,
        dark ? const Color(0xffffb18a) : const Color(0xffa33b00),
      ),
      <= 3 => (
        Icons.schedule,
        dark ? const Color(0xffffd47b) : const Color(0xff835000),
      ),
      _ => (Icons.check_circle_outline, Theme.of(context).colorScheme.primary),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ink.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: ink, size: 16),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                context.t.timing(days),
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: ink,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
