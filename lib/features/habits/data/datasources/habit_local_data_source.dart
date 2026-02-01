import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/habit_model.dart';
import '../../domain/entities/user_state.dart';

abstract class HabitLocalDataSource {
  Future<List<HabitModel>> getHabits();
  Future<void> cacheHabits(List<HabitModel> habits);

  Future<UserState> getUserState();
  Future<void> cacheUserState(UserState state);
}

const String CACHED_HABITS = 'CACHED_HABITS';
const String USER_STATE_KEY = 'USER_STATE';
const String LEGACY_POINTS_KEY = 'USER_POINTS'; // For migration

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

  @override
  Future<UserState> getUserState() async {
    final jsonString = sharedPreferences.getString(USER_STATE_KEY);

    if (jsonString != null) {
      // UserState exists, load it
      final json = jsonDecode(jsonString);
      return UserState.fromJson(json);
    } else {
      // First time or migration needed
      final habits = await getHabits();

      // Migrate from old points system if exists
      final legacyPoints = sharedPreferences.getInt(LEGACY_POINTS_KEY) ?? 0;

      // Create new UserState
      final newState = UserState(
        totalCoins: legacyPoints,
        currentStreak: 0, // Start fresh
        lastResetDate: DateTime.now(),
        habits: habits,
      );

      // Save it
      await cacheUserState(newState);

      return newState;
    }
  }

  @override
  Future<void> cacheUserState(UserState state) async {
    final jsonString = jsonEncode(state.toJson());
    await sharedPreferences.setString(USER_STATE_KEY, jsonString);
  }
}
