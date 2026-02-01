import 'package:flutter/material.dart';
import '../../../../core/utils/animation_utils.dart';

class PointsWidget extends StatelessWidget {
  final int points;

  const PointsWidget({super.key, required this.points});

  @override
  Widget build(BuildContext context) {
    return GentleScaleAnimation(
      key: ValueKey(points), // Pulse when points change
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary.withOpacity(0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star, color: Colors.amber, size: 18),
            const SizedBox(width: 6),
            _AnimatedCount(
              count: points,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(width: 2),
            const Text(
              "coins",
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                  color: Colors.amber),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedCount extends StatefulWidget {
  final int count;
  final TextStyle style;

  const _AnimatedCount({required this.count, required this.style});

  @override
  State<_AnimatedCount> createState() => _AnimatedCountState();
}

class _AnimatedCountState extends State<_AnimatedCount>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<int> _animation;
  int _oldCount = 0;

  @override
  void initState() {
    super.initState();
    _oldCount = widget.count;
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _animation = IntTween(begin: _oldCount, end: widget.count)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant _AnimatedCount oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.count != oldWidget.count) {
      _oldCount = oldWidget.count;
      _controller.reset();
      _animation = IntTween(begin: _oldCount, end: widget.count)
          .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Text(
          "${_animation.value}",
          style: widget.style,
        );
      },
    );
  }
}
