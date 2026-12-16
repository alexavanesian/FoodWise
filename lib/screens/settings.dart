import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../localization/strings.dart';
import '../widgets/common.dart';

class Settings extends StatelessWidget {
  final bool enabled, busy;
  final int days, minutes;
  final Future<void> Function(String key, Object value) change;
  final VoidCallback clear;
  const Settings({
    super.key,
    required this.enabled,
    required this.days,
    required this.minutes,
    required this.change,
    required this.clear,
    required this.busy,
  });
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final time = TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
    return AbsorbPointer(
      absorbing: busy,
      child: ListView(
        padding: padding,
        children: [
          if (busy) const LinearProgressIndicator(),
          if (kIsWeb)
            Panel(Text(t('androidReminders')))
          else
            Panel(
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Heading(t('reminders')),
                    value: enabled,
                    onChanged: (v) => change('enabled', v),
                  ),
                  gap,
                  DropdownButtonFormField<int>(
                    initialValue: days,
                    key: ValueKey(days),
                    decoration: InputDecoration(labelText: t('notify')),
                    items: [
                      for (final d in [1, 2, 3, 5, 7])
                        DropdownMenuItem(value: d, child: Text(t.before(d))),
                    ],
                    onChanged: (v) {
                      if (v != null) change('days', v);
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(t('time')),
                    trailing: Text(time.format(context)),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: time,
                      );
                      if (context.mounted && picked != null) {
                        await change(
                          'minutes',
                          picked.hour * 60 + picked.minute,
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          gap,
          Panel(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Heading(t('language')),
                for (final lang in ['en', 'hy'])
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(lang == 'hy' ? 'Հայերեն' : 'English'),
                    trailing: Icon(
                      lang == t.language
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                    ),
                    selected: lang == t.language,
                    onTap: () => change('language', lang),
                  ),
              ],
            ),
          ),
          gap,
          Panel(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Heading(t('data')),
                gap,
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                  ),
                  onPressed: () async {
                    if (await confirm(context, t('clear'), t('warning')) &&
                        context.mounted) {
                      clear();
                    }
                  },
                  icon: const Icon(Icons.delete_outline),
                  label: Text(t('clear')),
                ),
              ],
            ),
          ),
          gap,
          ListTile(
            title: Text(t('about')),
            subtitle: const Text('FoodWise v1.0'),
          ),
        ],
      ),
    );
  }
}
