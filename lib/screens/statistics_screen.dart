import 'package:flutter/material.dart';

import '../models/statistics.dart';
import '../localization/strings.dart';
import '../widgets/common.dart';

class StatisticsScreen extends StatefulWidget {
  final Statistics stats;
  const StatisticsScreen(this.stats, {super.key});
  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  bool? selectedUsed;
  @override
  Widget build(BuildContext context) {
    final stats = widget.stats;
    final t = context.t;
    final style = Theme.of(context).textTheme.headlineMedium;
    final total = stats.used + stats.wasted;
    final used = selectedUsed ?? stats.wasted == 0;
    final rows = used ? stats.usedBreakdown : stats.breakdown;
    final count = used ? stats.used : stats.wasted;
    final scheme = Theme.of(context).colorScheme;
    final wasteColor = scheme.brightness == Brightness.dark
        ? const Color(0xffffb68f)
        : const Color(0xffab4415);
    final accent = used ? scheme.primary : wasteColor;
    return ListView(
      padding: padding,
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        Heading(t('period')),
        const Divider(height: 24),
        Heading(t('share')),
        if (total > 0)
          Text(t('selectChart'), style: Theme.of(context).textTheme.bodySmall),
        for (final isUsed in [true, false])
          _OutcomeBar(
            label: t(isUsed ? 'used' : 'wasted'),
            count: isUsed ? stats.used : stats.wasted,
            percent: isUsed ? stats.usedPercent : stats.wastedPercent,
            color: isUsed ? scheme.primary : wasteColor,
            selected: total > 0 && used == isUsed,
            select: total == 0
                ? null
                : () => setState(() => selectedUsed = isUsed),
          ),
        if (total > 0) ...[
          gap,
          Semantics(
            liveRegion: true,
            child: Heading(t(used ? 'mostUsed' : 'top')),
          ),
          if (count == 0) Text(t(used ? 'noUsed' : 'noWaste')),
          for (final row in rows.take(3))
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(row.name)),
                      Text(
                        '${row.count}  •  ${(100 * row.count / count).round()}%',
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  LinearProgressIndicator(
                    value: row.count / count,
                    minHeight: 6,
                    color: accent,
                    backgroundColor: scheme.surfaceContainerHighest,
                  ),
                ],
              ),
            ),
        ] else
          Notice(t('noStats')),
        const Divider(height: 32),
        Heading(t('savings')),
        gap,
        if (stats.savings case final num price) ...[
          Text(t.money(price), style: style),
          Text('${t("priced")} • ${stats.priced} / ${stats.used}'),
        ] else
          Text(t('noPrices')),
      ],
    );
  }
}

class _OutcomeBar extends StatelessWidget {
  final String label;
  final int count, percent;
  final Color color;
  final bool selected;
  final VoidCallback? select;
  const _OutcomeBar({
    required this.label,
    required this.count,
    required this.percent,
    required this.color,
    required this.selected,
    required this.select,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: select,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(
                    selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: color,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(label)),
                  Text('$count  ($percent%)'),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: percent / 100,
                color: color,
                minHeight: 8,
                backgroundColor: Theme.of(
                  context,
                ).colorScheme.surfaceContainerHighest,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
