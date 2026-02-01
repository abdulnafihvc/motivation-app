import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../statistics/domain/utils/habit_statistics.dart';
import '../../../statistics/presentation/pages/daily_progress_page.dart';
import '../providers/habit_provider.dart';
import '../widgets/habit_item.dart';
import '../../../../core/utils/animation_utils.dart';

class FilteredHabitsPage extends StatelessWidget {
  final ScheduleFilter filter;

  const FilteredHabitsPage({
    super.key,
    required this.filter,
  });

  String get _title {
    switch (filter) {
      case ScheduleFilter.all:
        return 'All Habits';
      case ScheduleFilter.daily:
        return 'Daily Habits';
      case ScheduleFilter.weekday:
        return 'Weekday Habits';
      case ScheduleFilter.weekend:
        return 'Weekend Habits';
    }
  }

  IconData get _icon {
    switch (filter) {
      case ScheduleFilter.all:
        return Icons.grid_view_rounded;
      case ScheduleFilter.daily:
        return Icons.wb_sunny_rounded;
      case ScheduleFilter.weekday:
        return Icons.work_outline_rounded;
      case ScheduleFilter.weekend:
        return Icons.coffee_rounded;
    }
  }

  Color _getFilterColor(BuildContext context) {
    switch (filter) {
      case ScheduleFilter.all:
        return Theme.of(context).primaryColor;
      case ScheduleFilter.daily:
        return Colors.green;
      case ScheduleFilter.weekday:
        return Colors.purple;
      case ScheduleFilter.weekend:
        return Colors.teal;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Row(
          children: [
            Icon(_icon, size: 24),
            const SizedBox(width: 8),
            Text(_title),
          ],
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).primaryColor.withOpacity(0.00),
              Theme.of(context).scaffoldBackgroundColor.withOpacity(0.5),
            ],
          ),
        ),
        child: SafeArea(
          child: Consumer<HabitProvider>(
            builder: (context, provider, child) {
              if (provider.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              // Filter habits by schedule type
              final filteredHabits =
                  HabitStatisticsCalculator.filterHabitsBySchedule(
                provider.habits,
                filter,
              );

              if (filteredHabits.isEmpty) {
                return _buildEmptyState(context);
              }

              // Calculate statistics for this category
              final completedCount =
                  filteredHabits.where((h) => h.isCompletedToday).length;
              final totalCount = filteredHabits.length;
              final completionRate = totalCount > 0
                  ? (completedCount / totalCount * 100).toInt()
                  : 0;

              return Column(
                children: [
                  // Statistics Summary Card
                  _buildStatsSummary(
                    context,
                    completedCount,
                    totalCount,
                    completionRate,
                  ),
                  // View Detailed Progress Button
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DailyProgressPage(
                                initialFilter: filter,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.insights),
                        label: const Text('View Detailed Progress'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Habits List
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: filteredHabits.length,
                      itemBuilder: (context, index) {
                        final habit = filteredHabits[index];
                        return GentleSlideTransition(
                          delay: Duration(milliseconds: index * 50),
                          child: HabitItem(habit: habit),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildStatsSummary(
    BuildContext context,
    int completedCount,
    int totalCount,
    int completionRate,
  ) {
    final filterColor = _getFilterColor(context);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 100,
                height: 100,
                child: CircularProgressIndicator(
                  value: totalCount > 0 ? completedCount / totalCount : 0,
                  strokeWidth: 10,
                  backgroundColor: Colors.grey.withOpacity(0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(filterColor),
                ),
              ),
              Column(
                children: [
                  Icon(_icon, color: filterColor, size: 32),
                  const SizedBox(height: 4),
                  Text(
                    "$completionRate%",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: filterColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            "Today's Progress",
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            "$completedCount / $totalCount Completed",
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 8),
          Text(
            "$totalCount ${_getCategoryName()} in this category",
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).hintColor,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: GentleFadeTransition(
        delay: const Duration(milliseconds: 200),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _icon,
              size: 80,
              color: Colors.grey.withOpacity(0.3),
            ),
            const SizedBox(height: 16),
            Text(
              "No ${_getCategoryName().toLowerCase()} yet",
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.grey,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              "Create a habit with ${_getRepeatTypeText()} schedule",
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  String _getCategoryName() {
    switch (filter) {
      case ScheduleFilter.all:
        return 'habits';
      case ScheduleFilter.daily:
        return 'daily habits';
      case ScheduleFilter.weekday:
        return 'weekday habits';
      case ScheduleFilter.weekend:
        return 'weekend habits';
    }
  }

  String _getRepeatTypeText() {
    switch (filter) {
      case ScheduleFilter.all:
        return 'any';
      case ScheduleFilter.daily:
        return 'daily';
      case ScheduleFilter.weekday:
        return 'weekday';
      case ScheduleFilter.weekend:
        return 'weekend';
    }
  }
}
