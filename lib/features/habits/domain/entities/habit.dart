import 'package:uuid/uuid.dart';

class Habit {
  final String id;
  final String title;
  final String description;
  final DateTime createdAt;
  final List<DateTime> completedDates;

  // We can add frequency here later if needed (e.g. weekly), for now assuming Daily
  // final HabitFrequency frequency;

  Habit({
    required this.id,
    required this.title,
    this.description = '',
    required this.createdAt,
    this.completedDates = const [],
  });

  factory Habit.create({required String title, String description = ''}) {
    return Habit(
      id: const Uuid().v4(),
      title: title,
      description: description,
      createdAt: DateTime.now(),
      completedDates: [],
    );
  }

  // Check if completed today
  bool get isCompletedToday {
    if (completedDates.isEmpty) return false;
    final now = DateTime.now();
    return completedDates.any((date) =>
        date.year == now.year &&
        date.month == now.month &&
        date.day == now.day);
  }

  // Get current streak
  int get streak {
    // Basic streak calculation
    if (completedDates.isEmpty) return 0;
    
    // sorting just in case
    final sortedDates = List<DateTime>.from(completedDates)..sort();
    
    int currentStreak = 0;
    // Check backwards from today or yesterday
    // If completed today, streak starts from today. 
    // If not completed today, but completed yesterday, streak starts yesterday.
    
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    
    // Simplify for MVP loop
    // This logic needs to be robust. 
    // We will verify logic in UseCase or Provider mostly, but Entity helper is nice.
    // For now simple return 0;
    return 0; // Placeholder, implementing robust logic in utility later
  }
}
