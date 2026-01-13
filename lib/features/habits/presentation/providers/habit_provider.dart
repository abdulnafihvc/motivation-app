import 'package:flutter/material.dart';
import 'package:motivationapp/features/habits/data/models/habit_model.dart';
import '../../domain/entities/habit.dart';
import '../../domain/repositories/habit_repository.dart';

class HabitProvider extends ChangeNotifier {
  final HabitRepository repository;
  List<Habit> _habits = [];
  bool _isLoading = false;

  HabitProvider({required this.repository}) {
    loadHabits();
  }

  List<Habit> get habits => _habits;
  bool get isLoading => _isLoading;

  Future<void> loadHabits() async {
    _isLoading = true;
    notifyListeners();
    _habits = await repository.getHabits();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addHabit(String title, [String description = '']) async {
    final newHabit = Habit.create(title: title, description: description);

    // Optimistic Update
    _habits.add(newHabit);
    notifyListeners();

    try {
      await repository.saveHabit(newHabit);
    } catch (e) {
      // Revert if failed
      _habits.removeWhere((h) => h.id == newHabit.id);
      notifyListeners();
      // Re-throw or handle error logging
      debugPrint("Error adding habit: $e");
    }
  }

  Future<void> toggleHabitCompletion(String habitId) async {
    final index = _habits.indexWhere((h) => h.id == habitId);
    if (index == -1) return;

    final habit = _habits[index];
    final originalHabit = habit; // Store for revert
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    List<DateTime> newCompletedDates = List.from(habit.completedDates);

    // Check if already completed today
    final isCompletedToday = habit.isCompletedToday;

    if (isCompletedToday) {
      // Remove today
      newCompletedDates.removeWhere(
        (date) =>
            date.year == today.year &&
            date.month == today.month &&
            date.day == today.day,
      );
    } else {
      // Add today
      newCompletedDates.add(now);
    }

    final updatedHabit = HabitModel(
      id: habit.id,
      title: habit.title,
      description: habit.description,
      createdAt: habit.createdAt,
      completedDates: newCompletedDates,
    );

    // Optimistic Update
    _habits[index] = updatedHabit;
    notifyListeners();

    try {
      await repository.updateHabit(updatedHabit);
    } catch (e) {
      // Revert if failed
      _habits[index] = originalHabit;
      notifyListeners();
      debugPrint("Error toggling habit: $e");
    }
  }

  Future<void> deleteHabit(String id) async {
    await repository.deleteHabit(id);
    _habits.removeWhere((h) => h.id == id);
    notifyListeners();
  }
}
