import '../models/food.dart';
import '../models/statistics.dart';

abstract interface class FoodStore {
  Future<int> insertFood(Food food);
  Future<List<Food>> getFoods();
  Future<int> updateFood(Food food);
  Future<int> deleteFood(int id);
  Future<int> markFood(int id, String status);
  Future<Statistics> getStatistics();
  Future<int> deleteAllData();
}
