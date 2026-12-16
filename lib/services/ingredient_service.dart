import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/ingredient.dart';

class IngredientService {
  Future<List<Ingredient>> getIngredients() async {
    final url = Uri.https('www.themealdb.com', '/api/json/v1/1/list.php', {
      'i': 'list',
    });
    final response = await http.get(url).timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw Exception('Ingredient request failed');
    }
    final data =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    final items = data['meals'] as List;
    return items
        .cast<Map<String, dynamic>>()
        .map(Ingredient.fromJson)
        .where((item) => item.name.isNotEmpty && item.name.runes.length <= 100)
        .toList();
  }
}
