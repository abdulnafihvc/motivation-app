import 'package:flutter/material.dart';
import 'package:motivationapp/core/utils/popup_content_generator.dart';
import '../../../../core/services/notification_service.dart';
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

  /// Get habits sorted by time (timed habits first, then untimed by manual order)
  List<Habit> get sortedHabits {
    final timed = <Habit>[];
    final untimed = <Habit>[];

    for (final habit in _state.habits) {
      if (habit.hasTimed) {
        timed.add(habit);
      } else {
        untimed.add(habit);
      }
    }

    // Sort timed habits by effectiveTime (hour * 60 + minute)
    timed.sort((a, b) {
      final aTime = a.effectiveTime!;
      final bTime = b.effectiveTime!;
      final aMinutes = aTime.hour * 60 + aTime.minute;
      final bMinutes = bTime.hour * 60 + bTime.minute;
      return aMinutes.compareTo(bMinutes);
    });

    // Sort untimed habits by manualOrder (nulls last)
    untimed.sort((a, b) {
      if (a.manualOrder == null && b.manualOrder == null) return 0;
      if (a.manualOrder == null) return 1;
      if (b.manualOrder == null) return -1;
      return a.manualOrder!.compareTo(b.manualOrder!);
    });

    return [...timed, ...untimed];
  }

  // Get habits that should be shown today based on repeat type
  List<Habit> get todaysHabits {
    final now = DateTime.now();
    debugPrint(
        'HabitProvider: Getting todaysHabits. Total habits: ${_state.habits.length}, Day: ${now.weekday}');
    final filtered =
        sortedHabits.where((habit) => habit.shouldShowOnDay(now)).toList();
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

      // Schedule notifications for incomplete habits
      await scheduleNotificationsForIncompleteHabits();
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
    TimeOfDay? fromTime,
    TimeOfDay? toTime,
    HabitRepeatType repeatType = HabitRepeatType.daily,
  }) async {
    // Calculate manual order for untimed habits
    int? manualOrder;
    if (fromTime == null && toTime == null && scheduledTime == null) {
      // Untimed habit - assign next manual order
      final untimedHabits = _state.habits.where((h) => !h.hasTimed).toList();
      final maxOrder = untimedHabits.isEmpty
          ? 0
          : untimedHabits
              .map((h) => h.manualOrder ?? 0)
              .reduce((a, b) => a > b ? a : b);
      manualOrder = maxOrder + 1;
    }

    final newHabit = Habit.create(
      title: title,
      description: description,
      notes: notes,
      scheduledTime: scheduledTime,
      fromTime: fromTime,
      toTime: toTime,
      manualOrder: manualOrder,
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

  /// Schedule notifications for all incomplete habits
  Future<void> scheduleNotificationsForIncompleteHabits() async {
    try {
      final notificationService = NotificationService();
      await notificationService.initialize();

      // Get today's incomplete habits
      final today = DateTime.now();
      final incompleteHabits = todaysHabits.where((habit) {
        final todayDate = DateTime(today.year, today.month, today.day);
        final isCompleted = habit.completedDates.any((date) =>
            date.year == todayDate.year &&
            date.month == todayDate.month &&
            date.day == todayDate.day);
        return !isCompleted;
      }).toList();

      debugPrint(
          '📅 Scheduling notifications for ${incompleteHabits.length} incomplete habits');

      // Schedule reminders for timed habits
      for (final habit in incompleteHabits) {
        if (habit.hasTimed && habit.effectiveTime != null) {
          await notificationService.scheduleHabitReminder(
            habitId: habit.id,
            habitTitle: habit.title,
            time: habit.effectiveTime!,
          );
        }
      }

      // Update end-of-day reminder with current incomplete count
      if (incompleteHabits.isNotEmpty) {
        await notificationService.scheduleEndOfDayReminder(
          incompleteCount: incompleteHabits.length,
          time: const TimeOfDay(hour: 21, minute: 0),
        );
      }

      debugPrint(
          '✅ Notifications scheduled for ${incompleteHabits.length} habits');
    } catch (e) {
      debugPrint('❌ Error scheduling habit notifications: $e');
    }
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
    TimeOfDay? fromTime,
    TimeOfDay? toTime,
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
      fromTime: fromTime,
      toTime: toTime,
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

  /// Reorder habits (only affects untimed habits)
  Future<void> reorderHabits(int oldIndex, int newIndex) async {
    // Get current sorted list to determine actual indices
    final sorted = sortedHabits;

    // Only allow reordering untimed habits
    final untimedHabits = sorted.where((h) => !h.hasTimed).toList();

    if (oldIndex >= untimedHabits.length || newIndex >= untimedHabits.length) {
      debugPrint('HabitProvider: Invalid reorder indices');
      return;
    }

    // Reorder the untimed habits
    final reordered = List<Habit>.from(untimedHabits);
    final item = reordered.removeAt(oldIndex);
    reordered.insert(newIndex, item);

    // Reassign manual orders
    for (int i = 0; i < reordered.length; i++) {
      reordered[i] = reordered[i].copyWith(manualOrder: i);
    }

    // Merge back with timed habits (replace untimed ones with reordered versions)
    final allHabits = List<Habit>.from(_state.habits.map((h) {
      // Replace with reordered version if untimed
      if (!h.hasTimed) {
        return reordered.firstWhere((r) => r.id == h.id, orElse: () => h);
      }
      return h;
    }));

    _state = _state.copyWith(habits: allHabits);
    notifyListeners();

    try {
      await repository.saveUserState(_state);
      debugPrint('HabitProvider: Successfully saved reordered habits');
    } catch (e) {
      debugPrint("Error reordering habits: $e");
      // Could revert here, but for simplicity we'll just log
    }
  }

  /// Check if morning popup should be shown
  bool shouldShowMorningPopup() {
    if (_state.lastMorningPopupShown == null) return true;

    final lastShown = _state.lastMorningPopupShown!;
    final now = DateTime.now();
    final lastShownDate =
        DateTime(lastShown.year, lastShown.month, lastShown.day);
    final today = DateTime(now.year, now.month, now.day);

    return today.isAfter(lastShownDate);
  }

  /// Mark morning popup as shown for today
  Future<void> markMorningPopupShown() async {
    _state = _state.copyWith(lastMorningPopupShown: DateTime.now());
    notifyListeners();

    try {
      await repository.saveUserState(_state);
      debugPrint('HabitProvider: Marked morning popup as shown');
    } catch (e) {
      debugPrint("Error marking morning popup: $e");
    }
  }
}
