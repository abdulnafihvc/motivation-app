import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../habits/presentation/providers/habit_provider.dart';
import '../../domain/utils/habit_statistics.dart';

import '../widgets/habit_progress_card.dart';
import '../widgets/consistency_legend.dart';
import '../widgets/progress_empty_state.dart';

class DailyProgressPage extends StatefulWidget {
  final ScheduleFilter? initialFilter;

  const DailyProgressPage({
    super.key,
    this.initialFilter,
  });

  @override
  State<DailyProgressPage> createState() => _DailyProgressPageState();
}

class _DailyProgressPageState extends State<DailyProgressPage> {
  TimeRange _selectedTimeRange = TimeRange.weekly;
  late ScheduleFilter _selectedScheduleFilter;

  @override
  void initState() {
    super.initState();
    // Use the initial filter if provided, otherwise default to all
    _selectedScheduleFilter = widget.initialFilter ?? ScheduleFilter.all;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Progress'),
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
        child: Consumer<HabitProvider>(
          builder: (context, provider, child) {
            if (provider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            final filteredHabits =
                HabitStatisticsCalculator.filterHabitsBySchedule(
              provider.habits,
              _selectedScheduleFilter,
            );

            // Calculate statistics
            final habitStats = filteredHabits.map((habit) {
              return HabitStatisticsCalculator.calculateHabitStats(
                habit,
                _selectedTimeRange,
              );
            }).toList();

            // Sort by percentage (highest first)
            habitStats.sort((a, b) => b.percentage.compareTo(a.percentage));

            if (filteredHabits.isEmpty) {
              return Column(
                children: [
                  _buildFilters(context),
                  const Expanded(child: ProgressEmptyState()),
                ],
              );
            }

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: _buildFilters(context),
                ),
                if (habitStats.isNotEmpty)
                  SliverToBoxAdapter(
                    child: _buildStatisticsSummary(context, habitStats),
                  ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      return HabitProgressCard(
                        stats: habitStats[index],
                      );
                    },
                    childCount: habitStats.length,
                  ),
                ),
                const SliverToBoxAdapter(
                  child: Column(
                    children: [
                      ConsistencyLegend(),
                      SizedBox(height: 24),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildFilters(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        children: [
          Expanded(
            child: _buildDropdownContainer(
              context,
              DropdownButtonHideUnderline(
                child: DropdownButton<TimeRange>(
                  value: _selectedTimeRange,
                  isExpanded: true,
                  icon: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  items: TimeRange.values.map((range) {
                    return DropdownMenuItem(
                      value: range,
                      child: Row(
                        children: [
                          Icon(
                            _getTimeRangeIcon(range),
                            size: 16,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            HabitStatisticsCalculator.getTimeRangeText(range),
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedTimeRange = value);
                    }
                  },
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildDropdownContainer(
              context,
              DropdownButtonHideUnderline(
                child: DropdownButton<ScheduleFilter>(
                  value: _selectedScheduleFilter,
                  isExpanded: true,
                  icon: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  items: ScheduleFilter.values.map((filter) {
                    return DropdownMenuItem(
                      value: filter,
                      child: Row(
                        children: [
                          Icon(
                            _getScheduleIcon(filter),
                            size: 16,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            HabitStatisticsCalculator.getScheduleFilterText(
                                filter),
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedScheduleFilter = value);
                    }
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownContainer(BuildContext context, Widget child) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).dividerColor.withOpacity(0.1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildStatisticsSummary(
      BuildContext context, List<HabitStatistics> stats) {
    final totalHabits = stats.length;
    final averageCompletion = stats.isEmpty
        ? 0.0
        : stats.map((s) => s.percentage).reduce((a, b) => a + b) / totalHabits;

    final excellentCount = stats
        .where((s) => s.consistencyLevel == ConsistencyLevel.excellent)
        .length;
    final needsImprovementCount = stats
        .where((s) => s.consistencyLevel == ConsistencyLevel.needsImprovement)
        .length;
    final requiresAttentionCount = stats
        .where((s) => s.consistencyLevel == ConsistencyLevel.requiresAttention)
        .length;

    final bestHabit = stats.isNotEmpty ? stats.first : null;
    final worstHabit = stats.isNotEmpty ? stats.last : null;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Overview',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  HabitStatisticsCalculator.getTimeRangeText(
                      _selectedTimeRange),
                  style: TextStyle(
                    color: Theme.of(context).primaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildSummaryItem(
                  context,
                  'Total Habits',
                  totalHabits.toString(),
                  Icons.article_rounded,
                  Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryItem(
                  context,
                  'Completion',
                  '${averageCompletion.toInt()}%',
                  Icons.pie_chart_rounded,
                  Theme.of(context).colorScheme.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildCompactBadge(
                  context,
                  excellentCount,
                  const Color(0xFF10B981),
                  'Excellent',
                ),
                _buildCompactBadge(
                  context,
                  needsImprovementCount,
                  const Color(0xFFF59E0B),
                  'Good',
                ),
                _buildCompactBadge(
                  context,
                  requiresAttentionCount,
                  const Color(0xFFEF4444),
                  'Weak',
                ),
              ],
            ),
          ),
          if (bestHabit != null || worstHabit != null) ...[
            const SizedBox(height: 20),
            if (bestHabit != null)
              _buildModernHabitHighlight(
                context,
                'Top Performer',
                bestHabit.habit.title,
                '${bestHabit.percentage.toInt()}%',
                const Color(0xFF10B981),
                Icons.emoji_events_rounded,
              ),
            if (worstHabit != null && worstHabit.percentage < 80) ...[
              const SizedBox(height: 12),
              _buildModernHabitHighlight(
                context,
                'Needs Focus',
                worstHabit.habit.title,
                '${worstHabit.percentage.toInt()}%',
                const Color(0xFFEF4444),
                Icons.trending_up_rounded,
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildSummaryItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const Spacer(),
              Text(
                value,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: color.withOpacity(0.8),
              fontWeight: FontWeight.w500,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactBadge(
    BuildContext context,
    int count,
    Color color,
    String label,
  ) {
    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(color: color.withOpacity(0.3), width: 2),
          ),
          child: Center(
            child: Text(
              count.toString(),
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            color: Theme.of(context).hintColor,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildModernHabitHighlight(
    BuildContext context,
    String label,
    String habitName,
    String percentage,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: Theme.of(context).dividerColor.withOpacity(0.05)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: Theme.of(context).hintColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  habitName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Text(
            percentage,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getTimeRangeIcon(TimeRange range) {
    switch (range) {
      case TimeRange.daily:
        return Icons.today_rounded;
      case TimeRange.weekly:
        return Icons.date_range_rounded;
      case TimeRange.monthly:
        return Icons.calendar_month_rounded;
      case TimeRange.yearly:
        return Icons.history_edu_rounded;
      case TimeRange.lifetime:
        return Icons.all_inclusive_rounded;
    }
  }

  IconData _getScheduleIcon(ScheduleFilter filter) {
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
}
