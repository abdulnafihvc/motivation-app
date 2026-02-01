import 'package:flutter/material.dart';
import '../../domain/utils/habit_statistics.dart';

class TimeRangeFilter extends StatelessWidget {
  final TimeRange selectedRange;
  final Function(TimeRange) onRangeSelected;

  const TimeRangeFilter({
    super.key,
    required this.selectedRange,
    required this.onRangeSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _buildFilterButton(
            context,
            TimeRange.daily,
            Icons.today,
          ),
          const SizedBox(width: 8),
          _buildFilterButton(
            context,
            TimeRange.weekly,
            Icons.view_week,
          ),
          const SizedBox(width: 8),
          _buildFilterButton(
            context,
            TimeRange.monthly,
            Icons.calendar_month,
          ),
          const SizedBox(width: 8),
          _buildFilterButton(
            context,
            TimeRange.yearly,
            Icons.date_range,
          ),
          const SizedBox(width: 8),
          _buildFilterButton(
            context,
            TimeRange.lifetime,
            Icons.all_inclusive,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterButton(
    BuildContext context,
    TimeRange range,
    IconData icon,
  ) {
    final isSelected = selectedRange == range;
    final text = HabitStatisticsCalculator.getTimeRangeText(range);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onRangeSelected(range),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).brightness == Brightness.dark
                    ? Colors.grey[800]
                    : Colors.grey[200],
            borderRadius: BorderRadius.circular(12),
            border: isSelected
                ? Border.all(
                    color: Theme.of(context).colorScheme.primary,
                    width: 2,
                  )
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected
                    ? Colors.white
                    : Theme.of(context).textTheme.bodyMedium?.color,
              ),
              const SizedBox(width: 6),
              Text(
                text,
                style: TextStyle(
                  color: isSelected
                      ? Colors.white
                      : Theme.of(context).textTheme.bodyMedium?.color,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
