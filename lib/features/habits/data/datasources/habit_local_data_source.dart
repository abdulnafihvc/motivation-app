import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/habit_model.dart';

abstract class HabitLocalDataSource {
  Future<List<HabitModel>> getHabits();
  Future<void> cacheHabits(List<HabitModel> habits);
}

const String CACHED_HABITS = 'CACHED_HABITS';

class HabitLocalDataSourceImpl implements HabitLocalDataSource {
  final SharedPreferences sharedPreferences;

  HabitLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<List<HabitModel>> getHabits() async {
    final jsonString = sharedPreferences.getString(CACHED_HABITS);
    if (jsonString != null) {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList.map((e) => HabitModel.fromJson(e)).toList();
    } else {
      return [];
    }
  }

  @override
  Future<void> cacheHabits(List<HabitModel> habits) {
    final jsonList = habits.map((e) => e.toJson()).toList();
    return sharedPreferences.setString(CACHED_HABITS, jsonEncode(jsonList));
  }
}
