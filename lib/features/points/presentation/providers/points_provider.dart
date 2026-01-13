import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PointsProvider extends ChangeNotifier {
  final SharedPreferences prefs;
  static const String POINTS_KEY = 'USER_POINTS';

  int _points = 0;

  PointsProvider({required this.prefs}) {
    _points = prefs.getInt(POINTS_KEY) ?? 0;
  }

  int get points => _points;

  Future<void> addPoints(int amount) async {
    _points += amount;
    if (_points < 0) _points = 0; // Never below zero
    await prefs.setInt(POINTS_KEY, _points);
    notifyListeners();
  }

  Future<bool> spendPoints(int amount) async {
    if (_points >= amount) {
      _points -= amount;
      await prefs.setInt(POINTS_KEY, _points);
      notifyListeners();
      return true;
    }
    return false;
  }
}
