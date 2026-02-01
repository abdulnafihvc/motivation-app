import 'package:flutter/material.dart';
import '../../domain/utils/habit_statistics.dart';

class ScheduleTypeFilter extends StatelessWidget {
  final ScheduleFilter selectedFilter;
  final Function(ScheduleFilter) onFilterSelected;

  const ScheduleTypeFilter({
    super.key,
    required this.selectedFilter,
    required this.onFilterSelected,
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
            ScheduleFilter.all,
            Icons.grid_view,
          ),
          const SizedBox(width: 8),
          _buildFilterButton(
            context,
            ScheduleFilter.daily,
            Icons.wb_sunny,
          ),
          const SizedBox(width: 8),
          _buildFilterButton(
            context,
            ScheduleFilter.weekday,
            Icons.work,
          ),
          const SizedBox(width: 8),
          _buildFilterButton(
            context,
            ScheduleFilter.weekend,
            Icons.weekend,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterButton(
    BuildContext context,
    ScheduleFilter filter,
    IconData icon,
  ) {
    final isSelected = selectedFilter == filter;
    final text = HabitStatisticsCalculator.getScheduleFilterText(filter);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onFilterSelected(filter),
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
