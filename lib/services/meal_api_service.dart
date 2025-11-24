import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal_detail.dart';
import '../models/meal_summary.dart';

class TheMealDbService {
  TheMealDbService({http.Client? httpClient})
      : _client = httpClient ?? http.Client();

  static const String _baseUrl = 'www.themealdb.com';
  final http.Client _client;

  Future<List<Category>> fetchCategories() async {
    final uri = Uri.https(_baseUrl, '/api/json/v1/1/categories.php');
    final response = await _get(uri);
    _ensureSuccess(response);
    final jsonBody = json.decode(response.body) as Map<String, dynamic>;
    final list = (jsonBody['categories'] as List<dynamic>? ?? []);
    return list
        .map((e) => Category.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<MealSummary>> fetchMealsByCategory(String category) async {
    final uri = Uri.https(
      _baseUrl,
      '/api/json/v1/1/filter.php',
      {'c': category},
    );
    final response = await _get(uri);
    _ensureSuccess(response);
    final jsonBody = json.decode(response.body) as Map<String, dynamic>;
    final list = (jsonBody['meals'] as List<dynamic>? ?? []);
    return list
        .map((e) => MealSummary.fromFilterJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<MealSummary>> searchMeals(String query) async {
    final uri = Uri.https(
      _baseUrl,
      '/api/json/v1/1/search.php',
      {'s': query},
    );
    final response = await _get(uri);
    _ensureSuccess(response);
    final jsonBody = json.decode(response.body) as Map<String, dynamic>;
    final list = (jsonBody['meals'] as List<dynamic>? ?? []);
    return list
        .map((e) => MealSummary.fromSearchJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<MealDetail?> fetchMealDetail(String id) async {
    final uri = Uri.https(
      _baseUrl,
      '/api/json/v1/1/lookup.php',
      {'i': id},
    );
    final response = await _get(uri);
    _ensureSuccess(response);
    final jsonBody = json.decode(response.body) as Map<String, dynamic>;
    final list = (jsonBody['meals'] as List<dynamic>? ?? []);
    if (list.isEmpty) return null;
    return MealDetail.fromJson(list.first as Map<String, dynamic>);
  }

  Future<MealDetail?> fetchRandomMeal() async {
    final uri = Uri.https(_baseUrl, '/api/json/v1/1/random.php');
    final response = await _get(uri);
    _ensureSuccess(response);
    final jsonBody = json.decode(response.body) as Map<String, dynamic>;
    final list = (jsonBody['meals'] as List<dynamic>? ?? []);
    if (list.isEmpty) return null;
    return MealDetail.fromJson(list.first as Map<String, dynamic>);
  }

  Future<http.Response> _get(Uri uri) {
    return _client
        .get(uri)
        .timeout(const Duration(seconds: 15), onTimeout: () {
      throw TimeoutException('Network request to ${uri.toString()} timed out');
    });
  }

  void _ensureSuccess(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw http.ClientException(
        'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        response.request?.url,
      );
    }
  }
}


