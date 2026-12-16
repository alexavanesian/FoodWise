import '../lib/models/food.dart';
import '../lib/models/statistics.dart';
import '../lib/models/ingredient.dart';

int checks = 0;
void check(bool ok, String label) {
  if (!ok) throw StateError(label);
  checks++;
}

void main() {
  final food = Food(
    name: 'Թարմ կաթ',
    quantity: 0.5,
    unit: 'l',
    category: 'fridge',
    expires: DateTime(2028, 3, 1),
    added: DateTime(2028, 2, 23),
  );
  final map = food.toMap();
  check(
    !map.containsKey('id') && map['priceCents'] == null,
    'auto id, no price',
  );
  final saved = Food.fromMap({...map, 'id': 7, 'priceCents': 12550});
  check(
    saved.id == 7 && saved.price == 125.5 && saved.quantity == 0.5,
    'saved item',
  );
  check(saved.toMap()['priceCents'] == 12550, 'exact price');
  check(saved.daysFrom(DateTime(2028, 2, 28, 23, 59)) == 2, 'leap day');
  check(saved.daysFrom(DateTime(2028, 3, 1, 23)) == 0, 'same day');
  check(saved.daysFrom(DateTime(2028, 3, 2)) == -1, 'expired');
  check(
    saved.matches(' ԿԱԹ ', 'all') && saved.matches('թարմ', 'fridge'),
    'Armenian search',
  );
  check(
    !saved.matches('կաթ', 'pantry') && !saved.matches('bread', 'all'),
    'combined filter',
  );
  check(isoDate(saved.expires) == '2028-03-01', 'date round trip');
  final empty = Statistics.fromRows([]);
  check(
    empty.usedPercent == 0 && empty.wastedPercent == 0 && empty.savings == null,
    'empty history',
  );
  final used = {'status': 'used', 'amount': 1, 'priced': 0, 'cents': null};
  final wasted = {
    'status': 'wasted',
    'name': 'Bread',
    'amount': 1,
    'priced': 1,
    'cents': 800,
  };
  check(
    Statistics.fromRows([used, wasted]).savings == null,
    'exclude wasted price',
  );
  check(
    Statistics.fromRows([
          {...used, 'priced': 1, 'cents': 0},
        ]).savings ==
        0,
    'free item',
  );
  final stats = Statistics.fromRows([
    used,
    {...used, 'priced': 1, 'cents': 12550},
    wasted,
  ]);
  check(
    stats.used == 2 && stats.usedPercent == 67 && stats.wastedPercent == 33,
    'rounded proportions',
  );
  check(stats.priced == 1 && stats.savings == 125.5, 'recorded prices only');
  check(
    stats.breakdown.single.name == 'Bread' && stats.breakdown.single.count == 1,
    'waste breakdown',
  );
  check(
    Ingredient.fromJson({'strIngredient': ' Milk '}).name == 'Milk',
    'ingredient JSON',
  );
  print('$checks model checks passed.');
}
