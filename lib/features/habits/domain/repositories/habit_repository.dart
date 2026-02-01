import 'package:motivationapp/features/habits/domain/entities/habit.dart'
    show Habit;
import 'package:motivationapp/features/habits/domain/entities/user_state.dart'
    show UserState;

abstract class HabitRepository {
  Future<List<Habit>> getHabits();
  Future<void> saveHabit(Habit habit);
  Future<void> deleteHabit(String id);
  Future<void> updateHabit(Habit habit);

  // UserState management for unified state persistence
  Future<UserState> getUserState();
  Future<void> saveUserState(UserState state);
}
