import 'food.dart';

List<Map<String, dynamic>> sampleRows(
  DateTime today, {
  required bool armenian,
}) {
  DateTime day(int offset) =>
      DateTime(today.year, today.month, today.day + offset);
  final rows = <Map<String, dynamic>>[];
  void add(
    String en,
    String hy,
    num quantity,
    String unit,
    String category,
    int expires,
    int price, [
    String status = 'active',
  ]) {
    final food = Food(
      name: armenian ? hy : en,
      quantity: quantity,
      unit: unit,
      category: category,
      expires: day(expires),
      added: day(-14),
      price: price,
    );
    rows.add({
      ...food.toMap(),
      'id': rows.length + 1,
      'status': status,
      if (status != 'active') 'completed': isoDate(day(expires)),
    });
  }

  add('Yogurt', 'Մածուն', 400, 'g', 'fridge', -1, 550);
  add('Milk', 'Կաթ', 1, 'l', 'fridge', 0, 620);
  add('Bread', 'Հաց', 1, 'piece', 'pantry', 1, 300);
  add('Tomatoes', 'Լոլիկ', 0.5, 'kg', 'fridge', 3, 480);
  add('Rice', 'Բրինձ', 1, 'kg', 'pantry', 60, 1100);
  add('Peas', 'Ոլոռ', 500, 'g', 'freezer', 35, 950);
  for (final offset in [-12, -8, -3]) {
    add('Eggs', 'Ձու', 6, 'piece', 'fridge', offset, 510, 'used');
    add('Apples', 'Խնձոր', 1, 'kg', 'pantry', offset, 450, 'used');
  }
  add('Bread', 'Հաց', 1, 'piece', 'pantry', -10, 300, 'wasted');
  add('Bread', 'Հաց', 1, 'piece', 'pantry', -2, 300, 'wasted');
  add('Milk', 'Կաթ', 1, 'l', 'fridge', -6, 620, 'wasted');
  return rows;
}
