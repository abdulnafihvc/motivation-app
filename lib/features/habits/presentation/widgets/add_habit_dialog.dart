import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/utils/animation_utils.dart';
import '../../domain/entities/habit.dart';
import '../providers/habit_provider.dart';

class AddHabitDialog extends StatefulWidget {
  const AddHabitDialog({super.key});

  static void show(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Dismiss",
      transitionDuration: AnimationConstants.durationMedium,
      pageBuilder: (ctx, anim1, anim2) {
        return Container(); // Not used because we use transitionBuilder
      },
      transitionBuilder: (ctx, anim1, anim2, child) {
        // Curve the animation
        final curvedValue = Curves.easeOut.transform(anim1.value);
        return Transform.scale(
          scale: 0.95 + (0.05 * curvedValue), // Subtle scale 0.95 -> 1.0
          child: Opacity(
            opacity: curvedValue,
            child: const AddHabitDialog(),
          ),
        );
      },
    );
  }

  @override
  State<AddHabitDialog> createState() => _AddHabitDialogState();
}

class _AddHabitDialogState extends State<AddHabitDialog> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  TimeOfDay? _fromTime;
  TimeOfDay? _toTime;
  HabitRepeatType _repeatType = HabitRepeatType.daily;

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectFromTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _fromTime ?? TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        _fromTime = picked;
      });
    }
  }

  Future<void> _selectToTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _toTime ?? TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        _toTime = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Theme.of(context).cardColor,
      title: Text("New Habit", style: Theme.of(context).textTheme.titleLarge),
      contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      content: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: 200,
          maxHeight: (MediaQuery.of(context).size.height -
                  MediaQuery.of(context).viewInsets.bottom -
                  280)
              .clamp(200, double.infinity),
        ),
        child: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title field
                TextField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: "Title",
                    hintText: "Drink Water, Read Book...",
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                  ),
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                ),
                const SizedBox(height: 16),

                // Notes field - reduced size
                TextField(
                  controller: _notesController,
                  decoration: const InputDecoration(
                    labelText: "Notes (optional)",
                    hintText: "Add any details...",
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                  ),
                  maxLines: 2,
                  textCapitalization: TextCapitalization.sentences,
                ),
                const SizedBox(height: 16),

                // Time range pickers
                Text(
                  "Scheduled Time (optional)",
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    // From Time
                    Expanded(
                      child: InkWell(
                        onTap: _selectFromTime,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: Theme.of(context).dividerColor),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'From',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: Colors.grey,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.access_time, size: 16),
                                  const SizedBox(width: 8),
                                  Text(
                                    _fromTime != null
                                        ? _fromTime!.format(context)
                                        : "Not set",
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                  const Spacer(),
                                  if (_fromTime != null)
                                    GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _fromTime = null;
                                        });
                                      },
                                      child: const Icon(Icons.clear, size: 16),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // To Time
                    Expanded(
                      child: InkWell(
                        onTap: _selectToTime,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: Theme.of(context).dividerColor),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'To',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: Colors.grey,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.access_time, size: 16),
                                  const SizedBox(width: 8),
                                  Text(
                                    _toTime != null
                                        ? _toTime!.format(context)
                                        : "Not set",
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                  const Spacer(),
                                  if (_toTime != null)
                                    GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _toTime = null;
                                        });
                                      },
                                      child: const Icon(Icons.clear, size: 16),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Repeat type selector
                Text(
                  "Repeat",
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text("Daily"),
                      selected: _repeatType == HabitRepeatType.daily,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _repeatType = HabitRepeatType.daily;
                          });
                        }
                      },
                    ),
                    ChoiceChip(
                      label: const Text("Weekdays"),
                      selected: _repeatType == HabitRepeatType.weekdays,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _repeatType = HabitRepeatType.weekdays;
                          });
                        }
                      },
                    ),
                    ChoiceChip(
                      label: const Text("Weekends"),
                      selected: _repeatType == HabitRepeatType.weekends,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _repeatType = HabitRepeatType.weekends;
                          });
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: const Text("Add"),
        ),
      ],
    );
  }

  void _submit() {
    if (_titleController.text.isNotEmpty) {
      Provider.of<HabitProvider>(context, listen: false).addHabit(
        _titleController.text,
        notes: _notesController.text,
        fromTime: _fromTime,
        toTime: _toTime,
        repeatType: _repeatType,
      );
      Navigator.pop(context);
    }
  }
}
