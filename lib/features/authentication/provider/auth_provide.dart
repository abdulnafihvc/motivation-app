import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  final SharedPreferences sharedPreferences;
  bool _isLoggedIn = false;

  AuthProvider({required this.sharedPreferences});

  bool get isLoggedIn => _isLoggedIn;

  Future<void> checkLoginStatus() async {
    _isLoggedIn = sharedPreferences.getBool('is_logged_in') ?? false;
    notifyListeners();
  }

  Future<void> login() async {
    _isLoggedIn = true;
    await sharedPreferences.setBool('is_logged_in', true);
    notifyListeners();
  }

  Future<void> logout() async {
    _isLoggedIn = false;
    await sharedPreferences.setBool('is_logged_in', false);
    notifyListeners();
  }
}
