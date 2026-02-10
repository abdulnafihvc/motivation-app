import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/habit.dart';
import '../providers/habit_provider.dart';
import '../widgets/habit_item.dart';

/// Reorderable list widget for habits with drag-and-drop support
/// Only untimed habits can be reordered
class HabitsReorderableList extends StatelessWidget {
  const HabitsReorderableList({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<HabitProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final todaysHabits = provider.todaysHabits;
        if (todaysHabits.isEmpty) {
          return const Center(
            child: Text(
              "No habits for today.\nTap + to add one!",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          );
        }

        // Separate timed and untimed habits
        final timedHabits = todaysHabits.where((h) => h.hasTimed).toList();
        final untimedHabits = todaysHabits.where((h) => !h.hasTimed).toList();

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Timed habits section (not reorderable)
            if (timedHabits.isNotEmpty) ...[
              _buildSectionHeader(
                  context, 'Scheduled Habits', Icons.access_time),
              const SizedBox(height: 8),
              ...timedHabits.map((habit) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: HabitItem(habit: habit),
                  )),
              const SizedBox(height: 16),
            ],

            // Untimed habits section (reorderable)
            if (untimedHabits.isNotEmpty) ...[
              _buildSectionHeader(
                context,
                'Anytime Habits',
                Icons.drag_indicator,
                subtitle: 'Drag to reorder',
              ),
              const SizedBox(height: 8),
              _buildReorderableSection(context, untimedHabits, provider),
            ],
          ],
        );
      },
    );
  }

  Widget _buildSectionHeader(
    BuildContext context,
    String title,
    IconData icon, {
    String? subtitle,
  }) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            if (subtitle != null)
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey,
                    ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildReorderableSection(
    BuildContext context,
    List<Habit> untimedHabits,
    HabitProvider provider,
  ) {
    return ReorderableListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: untimedHabits.length,
      onReorder: (oldIndex, newIndex) {
        // Adjust newIndex if dragging down
        if (newIndex > oldIndex) {
          newIndex -= 1;
        }
        provider.reorderHabits(oldIndex, newIndex);
      },
      itemBuilder: (context, index) {
        final habit = untimedHabits[index];
        return Padding(
          key: ValueKey(habit.id),
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              // Drag handle
              ReorderableDragStartListener(
                index: index,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  child: Icon(
                    Icons.drag_handle,
                    color:
                        Theme.of(context).colorScheme.primary.withOpacity(0.5),
                  ),
                ),
              ),
              // Habit card
              Expanded(child: HabitItem(habit: habit)),
            ],
          ),
        );
      },
    );
  }
}
