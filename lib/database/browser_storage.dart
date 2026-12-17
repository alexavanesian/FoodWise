// Browser data persists in preferences. Practice data stays in memory.
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/food.dart';
import '../models/statistics.dart';

import 'food_store.dart';

class DatabaseHelper implements FoodStore {
  DatabaseHelper._();
  DatabaseHelper.practice(this._samples);
  List<Map<String, dynamic>>? _samples;
  static final instance = DatabaseHelper._();
  static const _key = 'foodwise.browser.foods';

  Future<List<Map<String, dynamic>>> _read() async {
    if (_samples case final rows?) return rows;
    final prefs = await SharedPreferences.getInstance();
    final rows = jsonDecode(prefs.getString(_key) ?? '[]') as List;
    return rows.cast<Map<String, dynamic>>();
  }

  Future<void> _save(List<Map<String, dynamic>> rows) async {
    if (_samples != null) {
      _samples = rows;
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setString(_key, jsonEncode(rows))) {
      throw StateError('Browser storage unavailable');
    }
  }

  @override
  Future<int> insertFood(Food food) async {
    final rows = await _read();
    final id = rows.isEmpty ? 1 : (rows.last['id'] as int) + 1;
    rows.add({...food.toMap(), 'id': id, 'status': 'active'});
    await _save(rows);
    return id;
  }

  @override
  Future<List<Food>> getFoods() async {
    final rows = await _read();
    final items = rows
        .where((row) => row['status'] == 'active')
        .map(Food.fromMap)
        .toList();
    items.sort((a, b) {
      final order = a.expires.compareTo(b.expires);
      return order == 0 ? a.id!.compareTo(b.id!) : order;
    });
    return items;
  }

  Future<int> _change(int id, Map<String, Object?>? values) async {
    final rows = await _read();
    final index = rows.indexWhere(
      (row) => row['id'] == id && row['status'] == 'active',
    );
    if (index < 0) return 0;
    if (values == null) {
      rows.removeAt(index);
    } else {
      rows[index].addAll(values);
    }
    await _save(rows);
    return 1;
  }

  @override
  Future<int> updateFood(Food food) => _change(food.id!, food.toMap());
  @override
  Future<int> deleteFood(int id) => _change(id, null);
  @override
  Future<int> markFood(int id, String status) {
    if (status != 'used' && status != 'wasted') {
      throw ArgumentError.value(status);
    }
    return _change(id, {
      'status': status,
      'completed': isoDate(DateTime.now()),
    });
  }

  @override
  Future<Statistics> getStatistics() async {
    final today = DateTime.now();
    final start = isoDate(DateTime(today.year, today.month, today.day - 29));
    final groups = <String, Map<String, dynamic>>{};
    for (final row in await _read()) {
      final date = row['completed'] as String?;
      if (date == null ||
          date.compareTo(start) < 0 ||
          date.compareTo(isoDate(today)) > 0) {
        continue;
      }
      final name = row['name'] as String;
      final key = '${row["status"]}:${name.toLowerCase()}';
      final group = groups.putIfAbsent(
        key,
        () => {
          'name': name,
          'status': row['status'],
          'amount': 0,
          'priced': 0,
          'cents': 0,
        },
      );
      group['amount']++;
      if (row['priceCents'] != null) {
        group['priced']++;
        group['cents'] += row['priceCents'];
      }
    }
    final totals = groups.values.toList();
    totals.sort((a, b) {
      final order = (b['amount'] as int).compareTo(a['amount'] as int);
      return order == 0
          ? (a['name'] as String).compareTo(b['name'] as String)
          : order;
    });
    return Statistics.fromRows(totals);
  }

  @override
  Future<int> deleteAllData() async {
    final rows = await _read();
    await _save([]);
    return rows.length;
  }
}
