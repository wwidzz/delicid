import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoriteRecipeData {
  static final ValueNotifier<List<Map<String, dynamic>>> likedRecipes =
      ValueNotifier([]);

  static final ValueNotifier<List<Map<String, dynamic>>> savedRecipes =
      ValueNotifier([]);

  static final ValueNotifier<Map<String, double>> recipeRatings =
      ValueNotifier({});

  static String? _activeUsername;

  static Future<void> activateAccount(String username) async {
    final normalizedUsername = username.trim().toLowerCase();
    if (normalizedUsername.isEmpty) {
      throw ArgumentError.value(username, 'username', 'Must not be empty.');
    }

    _activeUsername = normalizedUsername;
    likedRecipes.value = [];
    savedRecipes.value = [];
    recipeRatings.value = {};
    await loadFavorites();
  }

  static void clearActiveAccount() {
    _activeUsername = null;
    likedRecipes.value = [];
    savedRecipes.value = [];
    recipeRatings.value = {};
  }

  // Menyimpan data like dan bookmark ke penyimpanan lokal.
  static Future<void> saveFavorites() async {
    final username = _activeUsername;
    if (username == null) {
      throw StateError('No active account for saving favorites.');
    }

    final likedSnapshot = List<Map<String, dynamic>>.from(likedRecipes.value);
    final savedSnapshot = List<Map<String, dynamic>>.from(savedRecipes.value);
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('liked_recipes_$username', jsonEncode(likedSnapshot));

    await prefs.setString(
      'favorite_recipes_$username',
      jsonEncode(savedSnapshot),
    );
  }

  // Memuat kembali data like dan bookmark.
  static Future<void> loadFavorites() async {
    final username = _activeUsername;
    if (username == null) {
      likedRecipes.value = [];
      savedRecipes.value = [];
      recipeRatings.value = {};
      return;
    }

    final prefs = await SharedPreferences.getInstance();

    final likedData = prefs.getString('liked_recipes_$username');
    final savedData = prefs.getString('favorite_recipes_$username');
    final ratingsData = prefs.getString('recipe_ratings_$username');

    if (_activeUsername != username) {
      return;
    }

    likedRecipes.value = _decodeRecipes(likedData);
    savedRecipes.value = _decodeRecipes(savedData);
    recipeRatings.value = _decodeRatings(ratingsData);
  }

  static List<Map<String, dynamic>> _decodeRecipes(String? data) {
    if (data == null) {
      return [];
    }

    final decoded = jsonDecode(data) as List;
    return decoded
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }

  static Map<String, double> _decodeRatings(String? data) {
    if (data == null) {
      return {};
    }

    final decoded = jsonDecode(data) as Map<String, dynamic>;
    return decoded.map(
      (key, value) => MapEntry(key, (value as num).toDouble()),
    );
  }

  static String recipeRatingKey(Map<String, dynamic> recipe) {
    final name = recipe['name']?.toString().trim().toLowerCase();
    if (name == null || name.isEmpty) {
      throw ArgumentError.value(recipe, 'recipe', 'Recipe must have a name.');
    }
    return name;
  }

  static double? userRatingFor(Map<String, dynamic> recipe) {
    return recipeRatings.value[recipeRatingKey(recipe)];
  }

  static double displayRatingFor(Map<String, dynamic> recipe) {
    return userRatingFor(recipe) ??
        double.tryParse(recipe['rating']?.toString() ?? '') ??
        0;
  }

  static void setRecipeRating(
    Map<String, dynamic> recipe,
    double rating,
  ) {
    _requireActiveAccount();
    if (rating < 1 || rating > 5) {
      throw ArgumentError.value(rating, 'rating', 'Must be between 1 and 5.');
    }

    final ratings = Map<String, double>.from(recipeRatings.value)
      ..[recipeRatingKey(recipe)] = rating;
    recipeRatings.value = ratings;
    unawaited(_saveRecipeRatings());
  }

  static Future<void> _saveRecipeRatings() async {
    final username = _activeUsername;
    if (username == null) {
      throw StateError('No active account for saving recipe ratings.');
    }

    final ratingsSnapshot = Map<String, double>.from(recipeRatings.value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'recipe_ratings_$username',
      jsonEncode(ratingsSnapshot),
    );
  }

  static void toggleLiked(Map<String, dynamic> recipe) {
    _requireActiveAccount();
    final list = List<Map<String, dynamic>>.from(likedRecipes.value);

    final index = list.indexWhere((item) => item['name'] == recipe['name']);

    if (index >= 0) {
      list.removeAt(index);
    } else {
      list.add(recipe);
    }

    likedRecipes.value = list;
    unawaited(saveFavorites());
  }

  static void toggleSaved(Map<String, dynamic> recipe) {
    _requireActiveAccount();
    final list = List<Map<String, dynamic>>.from(savedRecipes.value);

    final index = list.indexWhere((item) => item['name'] == recipe['name']);

    if (index >= 0) {
      list.removeAt(index);
    } else {
      list.add(recipe);
    }

    savedRecipes.value = list;
    unawaited(saveFavorites());
  }

  static void _requireActiveAccount() {
    if (_activeUsername == null) {
      throw StateError('No active account for updating favorites.');
    }
  }

  static bool isLiked(String name) {
    return likedRecipes.value.any((recipe) => recipe['name'] == name);
  }

  static bool isSaved(String name) {
    return savedRecipes.value.any((recipe) => recipe['name'] == name);
  }
}
