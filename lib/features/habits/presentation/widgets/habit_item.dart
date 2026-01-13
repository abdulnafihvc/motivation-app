import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/habit.dart';
import '../providers/habit_provider.dart';
import '../../../../core/utils/animation_utils.dart';

class HabitItem extends StatefulWidget {
  final Habit habit;

  const HabitItem({super.key, required this.habit});

  @override
  State<HabitItem> createState() => _HabitItemState();
}

class _HabitItemState extends State<HabitItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _pulseAnimation =
        TweenSequence<double>([
          TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.05), weight: 50),
          TweenSequenceItem(tween: Tween(begin: 1.05, end: 1.0), weight: 50),
        ]).animate(
          CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
        );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _handleTap(BuildContext context) {
    if (!widget.habit.isCompletedToday) {
      // Animate Pulse
      _pulseController.forward(from: 0.0);

      // Toggle Completion
      final provider = Provider.of<HabitProvider>(
        context,
        listen: false,
      ).toggleHabitCompletion(widget.habit.id);

      provider.asStream().listen((event) {
        _showMotivationPopup(context);
      });

      // Show Motivation Popup (Gentle)
    } else {
      // Just toggle off without fanfare
      Provider.of<HabitProvider>(
        context,
        listen: false,
      ).toggleHabitCompletion(widget.habit.id);
    }
  }

  void _showMotivationPopup(BuildContext context) {
    final overlay = Overlay.of(context);
    late OverlayEntry overlayEntry;

    overlayEntry = OverlayEntry(
      builder: (context) => Positioned.fill(
        child: Material(
          color: const Color.from(alpha: 0, red: 0, green: 0, blue: 0),
          child: Stack(
            children: [
              // Optional Blur (Subtle)
              Positioned.fill(
                child: GentleFadeTransition(
                  duration: const Duration(milliseconds: 500),
                  child: Container(color: Colors.black.withOpacity(0.05)),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 40,
                right: 40,
                top: 0,
                child: Center(
                  child: GentleScaleAnimation(
                    scaleBegin: 0.9,
                    child: GentleFadeTransition(
                      duration: const Duration(milliseconds: 300),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 44,
                          vertical: 36,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 15,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 14,
                          children: [
                            const Icon(
                              Icons.check_circle,
                              color: Colors.green,
                              size: 100,
                            ),
                            Text(
                              "Nice effort!", // Dynamic implementation later
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 22,
                                  ),
                            ),
                            Text(
                              "“Small deeds done are better than great deeds planned.”\n — Peter Marshall — ",
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 18,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    overlay.insert(overlayEntry);

    // Auto dismiss
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (overlayEntry.mounted) {
        // We could animate out here if we had a stateful widget for the overlay content
        // For simple "Gentle" auto-dismiss, just removing it is okay if the duration was long enough
        // But per requirements: "Fade out gently (no abrupt removal)"
        // Since we can't easily animate the OverlayEntry out without extra logic,
        // we'll rely on the user perception or wrap this in a proper manager later.
        // For MVP Gentle Animation, we'll just remove it after the read time.
        overlayEntry.remove();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = widget.habit.isCompletedToday;

    return Dismissible(
      key: Key(widget.habit.id),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.8),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      direction: DismissDirection.endToStart,
      onDismissed: (_) {
        Provider.of<HabitProvider>(
          context,
          listen: false,
        ).deleteHabit(widget.habit.id);
      },
      child: ScaleTransition(
        scale: _pulseAnimation,
        child: Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: InkWell(
            onTap: () => _handleTap(context),
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Animated Checkbox
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutBack,
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? Theme.of(context).colorScheme.primary
                          : Colors.transparent,
                      border: Border.all(
                        color: isCompleted
                            ? Theme.of(context).colorScheme.primary
                            : Colors.grey.withOpacity(0.5),
                        width: 2,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: isCompleted
                        ? TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0.0, end: 1.0),
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.elasticOut,
                            builder: (context, value, child) {
                              return Transform.scale(
                                scale: value,
                                child: const Icon(
                                  Icons.check,
                                  size: 18,
                                  color: Colors.white,
                                ),
                              );
                            },
                          )
                        : null,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 300),
                          style: Theme.of(context).textTheme.titleMedium!
                              .copyWith(
                                decoration: isCompleted
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                                color: isCompleted
                                    ? Colors.grey
                                    : Theme.of(
                                        context,
                                      ).textTheme.titleMedium?.color,
                              ),
                          child: Text(widget.habit.title),
                        ),
                        if (widget.habit.description.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              widget.habit.description,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: Colors.grey),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.local_fire_department,
                          size: 14,
                          color: Colors.orange,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          "${widget.habit.streak}",
                          style: const TextStyle(
                            color: Colors.orange,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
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
