import 'package:flutter/material.dart';
import '../data/favorite_recipe_data.dart';
import '../pages/login_page.dart';

void logoutToLogin(BuildContext context) {
  FavoriteRecipeData.clearActiveAccount();

  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(
      builder: (context) => const LoginPage(),
    ),
    (route) => false,
  );
}