import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoriteRecipeData {
  static final ValueNotifier<List<Map<String, dynamic>>> likedRecipes =
      ValueNotifier([]);

  static final ValueNotifier<List<Map<String, dynamic>>> savedRecipes =
      ValueNotifier([]);

  static String? _activeUsername;

  static Future<void> activateAccount(String username) async {
    final normalizedUsername = username.trim().toLowerCase();
    if (normalizedUsername.isEmpty) {
      throw ArgumentError.value(username, 'username', 'Must not be empty.');
    }

    _activeUsername = normalizedUsername;
    likedRecipes.value = [];
    savedRecipes.value = [];
    await loadFavorites();
  }

  static void clearActiveAccount() {
    _activeUsername = null;
    likedRecipes.value = [];
    savedRecipes.value = [];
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
      return;
    }

    final prefs = await SharedPreferences.getInstance();

    final likedData = prefs.getString('liked_recipes_$username');
    final savedData = prefs.getString('favorite_recipes_$username');

    if (_activeUsername != username) {
      return;
    }

    likedRecipes.value = _decodeRecipes(likedData);
    savedRecipes.value = _decodeRecipes(savedData);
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
