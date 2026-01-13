import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/utils/animation_utils.dart';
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
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Theme.of(context).cardColor,
      title: Text("New Habit", style: Theme.of(context).textTheme.titleLarge),
      content: TextField(
        controller: _controller,
        decoration: const InputDecoration(
          hintText: "Drink Water, Read Book...",
          border: OutlineInputBorder(),
        ),
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        onSubmitted: (_) => _submit(),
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
    if (_controller.text.isNotEmpty) {
      Provider.of<HabitProvider>(context, listen: false)
          .addHabit(_controller.text);
      Navigator.pop(context);
    }
  }
}
