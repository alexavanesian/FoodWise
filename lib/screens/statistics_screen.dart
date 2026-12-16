import 'package:flutter/material.dart';

import '../models/statistics.dart';
import '../localization/strings.dart';
import '../widgets/common.dart';

class StatisticsScreen extends StatelessWidget {
  final Statistics stats;
  const StatisticsScreen(this.stats, {super.key});
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final style = Theme.of(context).textTheme.headlineMedium;
    final total = stats.used + stats.wasted;
    return ListView(
      padding: padding,
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        Row(
          children: [
            const Icon(Icons.date_range_outlined),
            const SizedBox(width: 10),
            Heading(t('period')),
          ],
        ),
        gap,
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final used in [true, false]) ...[
              if (!used) const SizedBox(width: 10),
              Expanded(
                child: Panel(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t(used ? 'used' : 'wasted'),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text('${used ? stats.used : stats.wasted}', style: style),
                      Text(
                        '${used ? stats.usedPercent : stats.wastedPercent}%',
                      ),
                    ],
                  ),
                  color: used
                      ? Theme.of(context).colorScheme.primaryContainer
                      : const Color(0xffffe5d6),
                ),
              ),
            ],
          ],
        ),
        gap,
        Panel(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Heading(t('savings')),
              gap,
              if (stats.savings case final num price) ...[
                Text(t.money(price), style: style),
                Text('${t("priced")} • ${stats.priced} / ${stats.used}'),
              ] else
                Text(t('noPrices')),
            ],
          ),
        ),
        gap,
        if (total == 0)
          Notice(t('noStats'))
        else
          Panel(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Heading(t('top')),
                gap,
                LinearProgressIndicator(
                  value: stats.used / total,
                  backgroundColor: const Color(0xffdf814c),
                  minHeight: 12,
                  borderRadius: BorderRadius.circular(8),
                ),
                gap,
                Text(
                  '${t("used")} ${stats.usedPercent}%  •  ${t("wasted")} ${stats.wastedPercent}%',
                ),
                const Divider(),
                if (stats.wasted == 0) Text(t('noWaste')),
                for (final row in stats.breakdown.take(3))
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(row.name),
                    trailing: Text(
                      '${row.count}  •  ${(100 * row.count / stats.wasted).round()}%',
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
