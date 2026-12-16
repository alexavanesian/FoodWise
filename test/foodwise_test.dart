import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foodwise/models/food.dart';
import 'package:foodwise/models/statistics.dart';
import 'package:foodwise/screens/food_form.dart';
import 'package:foodwise/screens/details.dart';
import 'package:foodwise/screens/inventory.dart';
import 'package:foodwise/screens/statistics_screen.dart';

Food food(String name, String category) => Food(
  id: 1,
  name: name,
  quantity: 1,
  unit: 'piece',
  category: category,
  added: DateTime(2026),
  expires: DateTime(2028),
);

void main() {
  testWidgets('statistics distinguish missing prices from recorded zero', (
    tester,
  ) async {
    Future<void> display(num? savings) async {
      final stats = Statistics(
        used: 2,
        wasted: 1,
        priced: savings == null ? 0 : 1,
        savings: savings,
        breakdown: [(name: 'Bread', count: 1)],
      );
      await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: StatisticsScreen(stats))),
      );
    }

    await display(null);
    expect(find.text('67%'), findsOneWidget);
    expect(find.text('33%'), findsOneWidget);
    expect(find.text('No recorded prices for used food'), findsOneWidget);
    expect(find.textContaining('֏'), findsNothing);
    await display(0);
    expect(find.text('0 ֏'), findsOneWidget);
    await display(125.5);
    expect(find.text('125.5 ֏'), findsOneWidget);
  });
  testWidgets('blank form rejects missing fields before saving', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: FoodForm()));
    await tester.ensureVisible(find.text('Save food'));
    await tester.tap(find.text('Save food'));
    await tester.pumpAndSettle();
    expect(find.text('Required'), findsNWidgets(3));
  });
  testWidgets('inventory combines search and storage filter', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Inventory(
            [food('Milk', 'fridge'), food('Beans', 'pantry')],
            (_) {},
            () {},
          ),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'mil');
    await tester.pumpAndSettle();
    expect(find.text('Milk'), findsOneWidget);
    expect(find.text('Beans'), findsNothing);
    await tester.tap(find.text('Pantry (1)'));
    await tester.pumpAndSettle();
    expect(find.text('No matching food'), findsOneWidget);
  });
  testWidgets('delete cancellation and edit leave original item intact', (
    tester,
  ) async {
    var changed = false;
    await tester.pumpWidget(
      MaterialApp(home: Details(food('Milk', 'fridge'), () => changed = true)),
    );
    await tester.ensureVisible(find.text('Delete food'));
    await tester.tap(find.text('Delete food'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Edit food'));
    await tester.tap(find.text('Edit food'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextFormField>(find.byType(TextFormField).first)
          .controller
          ?.text,
      'Milk',
    );
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(changed, isFalse);
  });
}
