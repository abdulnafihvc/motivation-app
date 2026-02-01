import 'package:flutter/material.dart';
import 'package:motivationapp/core/utils/popup_content_generator.dart';
import 'package:motivationapp/features/habits/data/models/habit_model.dart';
import 'package:motivationapp/features/habits/domain/services/coin_calculation_service.dart';
import '../../domain/entities/completion_popup_data.dart';
import '../../domain/entities/habit.dart';
import '../../domain/entities/user_state.dart';
import '../../domain/repositories/habit_repository.dart';
import '../../../points/domain/services/daily_reset_service.dart';

class HabitProvider extends ChangeNotifier {
  final HabitRepository repository;
  final DailyResetService dailyResetService;
  final CoinCalculationService coinCalculationService;

  UserState _state = UserState(
    lastResetDate: DateTime.now(),
    habits: [],
  );
  bool _isLoading = false;

  HabitProvider({
    required this.repository,
    required this.dailyResetService,
    required this.coinCalculationService,
  }) {
    initialize();
  }

  // Getters
  List<Habit> get habits => _state.habits;
  bool get isLoading => _isLoading;
  int get totalCoins => _state.totalCoins;
  int get currentStreak => _state.currentStreak;
  DateTime get lastResetDate => _state.lastResetDate;

  // Get habits that should be shown today based on repeat type
  List<Habit> get todaysHabits {
    final now = DateTime.now();
    debugPrint(
        'HabitProvider: Getting todaysHabits. Total habits: ${_state.habits.length}, Day: ${now.weekday}');
    final filtered =
        _state.habits.where((habit) => habit.shouldShowOnDay(now)).toList();
    debugPrint('HabitProvider: Filtered habits for today: ${filtered.length}');
    return filtered;
  }

  /// Initialize provider and check for daily reset
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Load UserState from repository
      _state = await repository.getUserState();

      // Check if daily reset is needed
      if (dailyResetService.shouldPerformReset(_state.lastResetDate)) {
        debugPrint('🔄 HabitProvider: Daily  reset needed');
        await dailyResetService.checkAndRunDailyCalculation();
        // Reload state after reset
        _state = await repository.getUserState();
      }
    } catch (e) {
      debugPrint('❌ HabitProvider initialization error: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Add a new habit
  Future<void> addHabit(
    String title, {
    String description = '',
    String notes = '',
    TimeOfDay? scheduledTime,
    HabitRepeatType repeatType = HabitRepeatType.daily,
  }) async {
    final newHabit = Habit.create(
      title: title,
      description: description,
      notes: notes,
      scheduledTime: scheduledTime,
      repeatType: repeatType,
    );

    // Optimistic Update
    final updatedHabits = List<Habit>.from(_state.habits)..add(newHabit);
    _state = _state.copyWith(habits: updatedHabits);
    debugPrint(
        'HabitProvider: Added habit "${newHabit.title}" (repeat: ${newHabit.repeatType}). Total habits now: ${_state.habits.length}');
    notifyListeners();

    try {
      await repository.saveUserState(_state);
      debugPrint(
          'HabitProvider: Successfully saved habit "${newHabit.title}" to repository');
    } catch (e) {
      // Revert if failed
      final revertedHabits =
          _state.habits.where((h) => h.id != newHabit.id).toList();
      _state = _state.copyWith(habits: revertedHabits);
      notifyListeners();
      debugPrint("Error adding habit: $e");
    }
  }

  /// Toggle habit completion and return popup data if applicable
  ///
  /// Returns CompletionPopupData only when marking as complete (not unchecking)
  Future<CompletionPopupData?> toggleHabitCompletion(String habitId) async {
    final index = _state.habits.indexWhere((h) => h.id == habitId);
    if (index == -1) return null;

    final habit = _state.habits[index];
    final wasCompletedToday = habit.isCompletedToday;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    List<DateTime> newCompletedDates = List.from(habit.completedDates);

    if (wasCompletedToday) {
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
      notes: habit.notes,
      scheduledTime: habit.scheduledTime,
      repeatType: habit.repeatType,
    );

    // Optimistic Update
    final updatedHabits = List<Habit>.from(_state.habits);
    updatedHabits[index] = updatedHabit;
    _state = _state.copyWith(habits: updatedHabits);
    notifyListeners();

    try {
      await repository.saveUserState(_state);

      // Show popup only when marking as complete (not unchecking)
      if (!wasCompletedToday && updatedHabit.isCompletedToday) {
        final todayHabits =
            _state.habits.where((h) => h.shouldShowOnDay(now)).toList();
        final completedCount =
            todayHabits.where((h) => h.isCompletedToday).length;
        final percentage = (completedCount / todayHabits.length) * 100.0;

        return CompletionPopupData(
          completionPercentage: percentage,
          motivationalQuote: PopupContentGenerator.getRandomQuote(),
          buttonText: PopupContentGenerator.getRandomButtonText(),
        );
      }
    } catch (e) {
      // Revert if failed
      final revertedHabits = List<Habit>.from(_state.habits);
      revertedHabits[index] = habit;
      _state = _state.copyWith(habits: revertedHabits);
      notifyListeners();
      debugPrint("Error toggling habit: $e");
    }

    return null;
  }

  /// Delete a habit
  Future<void> deleteHabit(String id) async {
    final updatedHabits = _state.habits.where((h) => h.id != id).toList();
    _state = _state.copyWith(habits: updatedHabits);
    notifyListeners();

    try {
      await repository.saveUserState(_state);
    } catch (e) {
      debugPrint("Error deleting habit: $e");
      // Reload from repository on error
      await initialize();
    }
  }

  /// Update an existing habit
  Future<void> updateHabit(
    String id, {
    String? title,
    String? description,
    String? notes,
    TimeOfDay? scheduledTime,
    HabitRepeatType? repeatType,
  }) async {
    final index = _state.habits.indexWhere((h) => h.id == id);
    if (index == -1) {
      debugPrint('HabitProvider: Habit not found for update: $id');
      return;
    }

    final oldHabit = _state.habits[index];
    final updatedHabit = oldHabit.copyWith(
      title: title,
      description: description,
      notes: notes,
      scheduledTime: scheduledTime,
      repeatType: repeatType,
    );

    // Optimistic Update
    final updatedHabits = List<Habit>.from(_state.habits);
    updatedHabits[index] = updatedHabit;
    _state = _state.copyWith(habits: updatedHabits);
    debugPrint(
        'HabitProvider: Updated habit "${updatedHabit.title}". Total habits: ${_state.habits.length}');
    notifyListeners();

    try {
      await repository.saveUserState(_state);
      debugPrint(
          'HabitProvider: Successfully saved updated habit "${updatedHabit.title}" to repository');
    } catch (e) {
      // Revert if failed
      final revertedHabits = List<Habit>.from(_state.habits);
      revertedHabits[index] = oldHabit;
      _state = _state.copyWith(habits: revertedHabits);
      notifyListeners();
      debugPrint("Error updating habit: $e");
    }
  }

  /// Get current progress percentage for today
  double getCurrentProgress() {
    return coinCalculationService.calculateCurrentProgress(_state.habits);
  }

  /// Get coin value per task for display
  double getCoinValuePerTask() {
    return coinCalculationService.getCoinValuePerTask(_state.habits);
  }

  /// Get formatted progress percentage string
  String getProgressPercentage() {
    return coinCalculationService.getProgressPercentage(_state.habits);
  }
}
