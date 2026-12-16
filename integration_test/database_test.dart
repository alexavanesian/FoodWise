import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:foodwise/database/database_helper.dart';
import 'package:foodwise/models/food.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('SQLite persistence, CRUD and history', (tester) async {
    final helper = DatabaseHelper.forTesting();
    await helper.deleteAllData();
    addTearDown(() async {
      await helper.deleteAllData();
      await (await helper.database).close();
    });
    Food item(String name, {int? id, num? price}) => Food(
      id: id,
      name: name,
      quantity: 1,
      unit: 'piece',
      category: 'fridge',
      added: DateTime.now(),
      expires: DateTime.now().add(const Duration(days: 3)),
      price: price,
    );
    final milk = await helper.insertFood(item('Կաթ'));
    await helper.updateFood(item('Milk', id: milk, price: 125.50));
    await (await helper.database).close();
    expect((await helper.getFoods()).single.name, 'Milk');
    final bread = await helper.insertFood(item('Bread'));
    final fruit = await helper.insertFood(item('Fruit', price: 50));
    final extra = await helper.insertFood(item('Extra'));
    expect(await helper.deleteFood(extra), 1);
    expect(await helper.markFood(milk, 'used'), 1);
    expect(await helper.markFood(milk, 'wasted'), 0);
    await helper.markFood(bread, 'used');
    await helper.markFood(fruit, 'wasted');
    expect(await helper.getFoods(), isEmpty);
    final stats = await helper.getStatistics();
    expect(stats.used, 2);
    expect(stats.wasted, 1);
    expect(stats.usedPercent, 67);
    expect(stats.savings, 125.50);
    expect(stats.breakdown.single.name, 'Fruit');
    expect(await helper.deleteAllData(), 3);
    expect((await helper.getStatistics()).savings, isNull);
  });
}
