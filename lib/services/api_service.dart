import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/meal.dart';

class ApiService {
  // Fetch a list of meals from TheMealDB public API.
  // Returns an empty list when no meals found.
  static Future<List<Meal>> fetchMeals() async {
    final url = Uri.parse(
      'https://www.themealdb.com/api/json/v1/1/search.php?s=',
    );
    try {
      final resp = await http.get(url).timeout(const Duration(seconds: 10));
      if (resp.statusCode != 200) {
        throw Exception('HTTP ${resp.statusCode}');
      }
      final Map<String, dynamic> jsonBody = jsonDecode(resp.body);
      final mealsJson = jsonBody['meals'];
      if (mealsJson == null) return [];
      return List<Meal>.from(mealsJson.map((m) => Meal.fromJson(m)));
    } catch (e) {
      // Rethrow so callers can show error UI and retry.
      throw Exception('Error fetching meals: $e');
    }
  }
}
