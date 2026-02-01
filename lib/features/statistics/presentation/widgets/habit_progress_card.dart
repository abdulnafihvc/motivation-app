import 'package:flutter/material.dart';
import 'package:motivationapp/features/habits/domain/entities/habit.dart';
import '../../domain/utils/habit_statistics.dart';
import '../../../habits/presentation/pages/filtered_habits_page.dart';

class HabitProgressCard extends StatefulWidget {
  final HabitStatistics stats;

  const HabitProgressCard({
    super.key,
    required this.stats,
  });

  @override
  State<HabitProgressCard> createState() => _HabitProgressCardState();
}

class _HabitProgressCardState extends State<HabitProgressCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _progressAnimation = Tween<double>(
      begin: 0.0,
      end: widget.stats.percentage / 100,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _getConsistencyColor() {
    switch (widget.stats.consistencyLevel) {
      case ConsistencyLevel.excellent:
        return const Color(0xFF10B981);
      case ConsistencyLevel.needsImprovement:
        return const Color(0xFFF59E0B);
      case ConsistencyLevel.requiresAttention:
        return const Color(0xFFEF4444);
    }
  }

  String _getRepeatTypeText() {
    switch (widget.stats.habit.repeatType) {
      case HabitRepeatType.daily:
        return 'daily';
      case HabitRepeatType.weekdays:
        return 'weekday';
      case HabitRepeatType.weekends:
        return 'weekend';
    }
  }

  Color _getRepeatTypeColor() {
    switch (widget.stats.habit.repeatType) {
      case HabitRepeatType.daily:
        return Colors.green;
      case HabitRepeatType.weekdays:
        return Colors.purple;
      case HabitRepeatType.weekends:
        return Colors.teal;
    }
  }

  ScheduleFilter _getScheduleFilter() {
    switch (widget.stats.habit.repeatType) {
      case HabitRepeatType.daily:
        return ScheduleFilter.daily;
      case HabitRepeatType.weekdays:
        return ScheduleFilter.weekday;
      case HabitRepeatType.weekends:
        return ScheduleFilter.weekend;
    }
  }

  @override
  Widget build(BuildContext context) {
    final consistencyColor = _getConsistencyColor();
    final consistencyText = HabitStatisticsCalculator.getConsistencyText(
      widget.stats.consistencyLevel,
    );

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: consistencyColor.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: Theme.of(context).dividerColor.withOpacity(0.05),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => FilteredHabitsPage(
                    filter: _getScheduleFilter(),
                  ),
                ),
              );
            },
            child: IntrinsicHeight(
              child: Row(
                children: [
                  // Left Accent Strip
                  Container(
                    width: 6,
                    color: consistencyColor,
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          // Header Row: Title and Percentage
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Left side: Title and badges
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.stats.habit.title,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        // Schedule badge
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _getRepeatTypeColor()
                                                .withOpacity(0.1),
                                            borderRadius:
                                                BorderRadius.circular(6),
                                            border: Border.all(
                                              color: _getRepeatTypeColor()
                                                  .withOpacity(0.2),
                                            ),
                                          ),
                                          child: Text(
                                            _getRepeatTypeText().toUpperCase(),
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 0.5,
                                              color: _getRepeatTypeColor(),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        // Consistency label
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: consistencyColor
                                                .withOpacity(0.15),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            consistencyText,
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: consistencyColor,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              // Right side: Percentage
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${widget.stats.percentage.toInt()}%',
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: consistencyColor,
                                    ),
                                  ),
                                  Text(
                                    '${widget.stats.completedDays} days',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: consistencyColor,
                                          fontWeight: FontWeight.w500,
                                          fontSize: 11,
                                        ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          // Progress Bar
                          AnimatedBuilder(
                            animation: _progressAnimation,
                            builder: (context, child) {
                              return ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: SizedBox(
                                  height: 6,
                                  child: LinearProgressIndicator(
                                    value: _progressAnimation.value,
                                    backgroundColor:
                                        consistencyColor.withOpacity(0.1),
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      consistencyColor,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
