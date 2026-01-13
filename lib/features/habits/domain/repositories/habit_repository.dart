import 'package:motivationapp/features/habits/domain/entities/habit.dart'
    show Habit;

abstract class HabitRepository {
  Future<List<Habit>> getHabits();
  Future<void> saveHabit(Habit habit);
  Future<void> deleteHabit(String id);
  Future<void> updateHabit(Habit habit);
}
