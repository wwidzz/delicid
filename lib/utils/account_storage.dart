
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AccountStorage {
  static const String _key = 'registered_accounts';

  // Menyimpan akun baru
  static Future<String?> registerAccount({
    required String username,
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final String? savedData = prefs.getString(_key);
    final List<dynamic> accounts =
        savedData == null ? [] : jsonDecode(savedData);

    // Periksa apakah username sudah digunakan
    final bool usernameExists = accounts.any(
      (account) =>
          account['username'].toString().toLowerCase() ==
          username.toLowerCase(),
    );

    if (usernameExists) {
      return 'Username sudah digunakan.';
    }

    // Simpan akun baru
    accounts.add({
      'username': username,
      'email': email,
      'password': password,
    });

    await prefs.setString(_key, jsonEncode(accounts));

    return null;
  }

  // Memeriksa akun saat Login
  static Future<bool> verifyLogin({
    required String username,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final String? savedData = prefs.getString(_key);

    if (savedData == null) {
      return false;
    }

    final List<dynamic> accounts = jsonDecode(savedData);

    return accounts.any(
      (account) =>
          account['username'].toString().toLowerCase() ==
              username.toLowerCase() &&
          account['password'] == password,
    );
  }
}
