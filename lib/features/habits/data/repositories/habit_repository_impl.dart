import 'package:motivationapp/features/habits/data/datasources/habit_local_data_source.dart';
import 'package:motivationapp/features/habits/data/models/habit_model.dart';
import 'package:motivationapp/features/habits/domain/entities/habit.dart';
import 'package:motivationapp/features/habits/domain/entities/user_state.dart';
import 'package:motivationapp/features/habits/domain/repositories/habit_repository.dart';

class HabitRepositoryImpl implements HabitRepository {
  final HabitLocalDataSource localDataSource;

  HabitRepositoryImpl({required this.localDataSource});

  @override
  Future<void> deleteHabit(String id) async {
    final habits = await localDataSource.getHabits();
    habits.removeWhere((element) => element.id == id);
    await localDataSource.cacheHabits(habits);
  }

  @override
  Future<List<Habit>> getHabits() async {
    // Return mock data if empty for first run demo
    final habits = await localDataSource.getHabits();
    if (habits.isEmpty) {
      // Optional: return empty or seed data. Returning empty for now.
      return [];
    }
    return habits;
  }

  @override
  Future<void> saveHabit(Habit habit) async {
    final habits = await localDataSource.getHabits();
    habits.add(HabitModel(
      id: habit.id,
      title: habit.title,
      description: habit.description,
      createdAt: habit.createdAt,
      completedDates: habit.completedDates,
      notes: habit.notes,
      scheduledTime: habit.scheduledTime,
      repeatType: habit.repeatType,
    ));
    await localDataSource.cacheHabits(habits);
  }

  @override
  Future<void> updateHabit(Habit habit) async {
    final habits = await localDataSource.getHabits();
    final index = habits.indexWhere((element) => element.id == habit.id);
    if (index >= 0) {
      habits[index] = HabitModel(
        id: habit.id,
        title: habit.title,
        description: habit.description,
        createdAt: habit.createdAt,
        completedDates: habit.completedDates,
        notes: habit.notes,
        scheduledTime: habit.scheduledTime,
        repeatType: habit.repeatType,
      );
      await localDataSource.cacheHabits(habits);
    }
  }

  @override
  Future<UserState> getUserState() async {
    return await localDataSource.getUserState();
  }

  @override
  Future<void> saveUserState(UserState state) async {
    await localDataSource.cacheUserState(state);
  }
}
