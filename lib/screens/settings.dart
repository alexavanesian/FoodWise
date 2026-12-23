import 'package:flutter/material.dart';

import '../localization/strings.dart';
import '../widgets/common.dart';

class Settings extends StatelessWidget {
  final bool enabled, busy, dark, demo;
  final VoidCallback toggleDemo;
  final int days, minutes;
  final Future<void> Function(String key, Object value) change;
  final VoidCallback clear;
  const Settings({
    super.key,
    required this.dark,
    required this.demo,
    required this.toggleDemo,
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
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t('dark')),
            value: dark,
            onChanged: (value) => change('dark', value),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t('demo')),
            subtitle: Text(t('demoHint')),
            value: demo,
            onChanged: (_) => toggleDemo(),
          ),
          if (!demo) ...[
            const Divider(height: 24),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(t('reminders')),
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
                  await change('minutes', picked.hour * 60 + picked.minute);
                }
              },
            ),
          ],
          const Divider(height: 24),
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
          const Divider(height: 24),
          Heading(t('data')),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              onPressed: () async {
                if (await confirm(
                      context,
                      t(demo ? 'sampleClear' : 'clear'),
                      t(demo ? 'sampleWarning' : 'warning'),
                    ) &&
                    context.mounted) {
                  clear();
                }
              },
              child: Text(t(demo ? 'sampleClear' : 'clear')),
            ),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t('about')),
            subtitle: const Text('FoodWise v1.0'),
          ),
        ],
      ),
    );
  }
}
