const categories = ['fridge', 'pantry', 'freezer'];
const units = ['piece', 'bottle', 'kg', 'g', 'l', 'ml'];

String isoDate(DateTime date) => date.toIso8601String().split('T').first;

class Food {
  final int? id;
  final String name, unit, category;
  final DateTime expires, added;
  final num quantity;
  final num? price;

  const Food({
    this.id,
    required this.name,
    required this.quantity,
    required this.unit,
    required this.category,
    required this.expires,
    required this.added,
    this.price,
  });

  Map<String, Object?> toMap() {
    return {
      'name': name.trim(),
      'quantity': quantity,
      'unit': unit,
      'category': category,
      'expires': isoDate(expires),
      'added': isoDate(added),
      // Store hundredths of a dram to keep sums exact.
      'priceCents': price == null ? null : (price! * 100).round(),
    };
  }

  factory Food.fromMap(Map<String, Object?> map) {
    final cents = map['priceCents'] as int?;
    return Food(
      id: map['id'] as int,
      name: map['name'] as String,
      quantity: map['quantity'] as num,
      unit: map['unit'] as String,
      category: map['category'] as String,
      expires: DateTime.parse(map['expires'] as String),
      added: DateTime.parse(map['added'] as String),
      price: cents == null ? null : cents / 100,
    );
  }

  int daysFrom(DateTime now) => DateTime.utc(
    expires.year,
    expires.month,
    expires.day,
  ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
  int get days => daysFrom(DateTime.now());

  bool matches(String query, String filter) =>
      (filter == 'all' || filter == category) &&
      name.toLowerCase().contains(query.trim().toLowerCase());
}
