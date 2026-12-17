class Statistics {
  final int used, wasted, priced;
  final num? savings;
  final List<({String name, int count})> breakdown;

  final List<({String name, int count})> usedBreakdown;
  const Statistics({
    this.usedBreakdown = const [],
    required this.used,
    required this.wasted,
    required this.priced,
    required this.savings,
    required this.breakdown,
  });

  int get usedPercent =>
      used + wasted == 0 ? 0 : (100 * used / (used + wasted)).round();
  int get wastedPercent => used + wasted == 0 ? 0 : 100 - usedPercent;

  factory Statistics.fromRows(List<Map<String, Object?>> rows) {
    int used = 0, wasted = 0, priced = 0, cents = 0;
    final usedBreakdown = <({String name, int count})>[];
    final breakdown = <({String name, int count})>[];
    for (final row in rows) {
      final count = row['amount'] as int;
      if (row['status'] == 'used') {
        used += count;
        if (row['name'] case final String name) {
          usedBreakdown.add((name: name, count: count));
        }
        priced += row['priced'] as int;
        cents += row['cents'] as int? ?? 0;
      } else if (row['status'] == 'wasted') {
        wasted += count;
        breakdown.add((name: row['name'] as String, count: count));
      }
    }
    return Statistics(
      used: used,
      wasted: wasted,
      priced: priced,
      savings: priced == 0 ? null : cents / 100,
      breakdown: breakdown,
      usedBreakdown: usedBreakdown,
    );
  }
}
