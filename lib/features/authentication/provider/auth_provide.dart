import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  final SharedPreferences sharedPreferences;
  bool _isLoggedIn = false;
  String _userName = '';
  String _userEmail = '';

  AuthProvider({required this.sharedPreferences}) {
    _loadUserProfile();
  }

  bool get isLoggedIn => _isLoggedIn;
  String get userName => _userName.isEmpty ? 'User\'s Name' : _userName;
  String get userEmail => _userEmail.isEmpty ? 'user@example.com' : _userEmail;

  Future<void> checkLoginStatus() async {
    _isLoggedIn = sharedPreferences.getBool('is_logged_in') ?? false;
    await _loadUserProfile();
    notifyListeners();
  }

  Future<void> _loadUserProfile() async {
    _userName = sharedPreferences.getString('user_name') ?? '';
    _userEmail = sharedPreferences.getString('user_email') ?? '';
  }

  Future<void> login({String? name, String? email}) async {
    _isLoggedIn = true;
    await sharedPreferences.setBool('is_logged_in', true);

    if (name != null && name.isNotEmpty) {
      _userName = name;
      await sharedPreferences.setString('user_name', name);
    }

    if (email != null && email.isNotEmpty) {
      _userEmail = email;
      await sharedPreferences.setString('user_email', email);
    }

    notifyListeners();
  }

  Future<void> logout() async {
    _isLoggedIn = false;
    await sharedPreferences.setBool('is_logged_in', false);
    notifyListeners();
  }

  Future<void> updateProfile({String? name, String? email}) async {
    if (name != null && name.isNotEmpty) {
      _userName = name;
      await sharedPreferences.setString('user_name', name);
    }

    if (email != null && email.isNotEmpty) {
      _userEmail = email;
      await sharedPreferences.setString('user_email', email);
    }

    notifyListeners();
  }
}
