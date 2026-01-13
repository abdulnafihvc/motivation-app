import 'package:flutter/material.dart';

/// Constants used for "Gentle Encouragement" animations.
class AnimationConstants {
  static const Duration durationShort = Duration(milliseconds: 150);
  static const Duration durationMedium = Duration(milliseconds: 300);
  static const Duration durationLong = Duration(milliseconds: 400); // Max allowed per philosophy

  static const Curve defaultCurve = Curves.easeOut;
  static const Curve bounceCurve = Curves.elasticOut; // Use sparingly
}

/// A wrapper for scaling widgets gently.
/// Used for button presses, card appearances, etc.
class GentleScaleAnimation extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final double scaleBegin;
  final double scaleEnd;
  final Curve curve;
  final VoidCallback? onAnimationComplete;

  const GentleScaleAnimation({
    super.key,
    required this.child,
    this.duration = AnimationConstants.durationMedium,
    this.scaleBegin = 0.95,
    this.scaleEnd = 1.0,
    this.curve = AnimationConstants.defaultCurve,
    this.onAnimationComplete,
  });

  @override
  State<GentleScaleAnimation> createState() => _GentleScaleAnimationState();
}

class _GentleScaleAnimationState extends State<GentleScaleAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _scaleAnimation = Tween<double>(begin: widget.scaleBegin, end: widget.scaleEnd)
        .animate(CurvedAnimation(parent: _controller, curve: widget.curve));

    _controller.forward().then((_) {
      widget.onAnimationComplete?.call();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: widget.child,
    );
  }
}

/// A wrapper for fading widgets in gently.
class GentleFadeTransition extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final double opacityBegin;
  final double opacityEnd;
  final Curve curve;
  final Duration delay;

  const GentleFadeTransition({
    super.key,
    required this.child,
    this.duration = AnimationConstants.durationMedium,
    this.opacityBegin = 0.0,
    this.opacityEnd = 1.0,
    this.curve = AnimationConstants.defaultCurve,
    this.delay = Duration.zero,
  });

  @override
  State<GentleFadeTransition> createState() => _GentleFadeTransitionState();
}

class _GentleFadeTransitionState extends State<GentleFadeTransition>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _opacityAnimation = Tween<double>(begin: widget.opacityBegin, end: widget.opacityEnd)
        .animate(CurvedAnimation(parent: _controller, curve: widget.curve));

    if (widget.delay != Duration.zero) {
      Future.delayed(widget.delay, () {
        if (mounted) _controller.forward();
      });
    } else {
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
    return FadeTransition(
      opacity: _opacityAnimation,
      child: widget.child,
    );
  }
}

/// A wrapper for sliding widgets in gently (e.g., Modals, Lists).
class GentleSlideTransition extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final Offset offsetBegin;
  final Offset offsetEnd;
  final Curve curve;
  final Duration delay;

  const GentleSlideTransition({
    super.key,
    required this.child,
    this.duration = AnimationConstants.durationMedium,
    this.offsetBegin = const Offset(0, 0.1), // Slight slide up by default
    this.offsetEnd = Offset.zero,
    this.curve = AnimationConstants.defaultCurve,
    this.delay = Duration.zero,
  });

  @override
  State<GentleSlideTransition> createState() => _GentleSlideTransitionState();
}

class _GentleSlideTransitionState extends State<GentleSlideTransition>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _slideAnimation = Tween<Offset>(begin: widget.offsetBegin, end: widget.offsetEnd)
        .animate(CurvedAnimation(parent: _controller, curve: widget.curve));

    if (widget.delay != Duration.zero) {
      Future.delayed(widget.delay, () {
        if (mounted) _controller.forward();
      });
    } else {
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
    return SlideTransition(
      position: _slideAnimation,
      child: widget.child,
    );
  }
}

/// A specialized widget for button press feedback (scale down then up).
class GentleButtonFeedback extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final double pressedScale;

  const GentleButtonFeedback({
    super.key,
    required this.child,
    required this.onTap,
    this.pressedScale = 0.95,
  });

  @override
  State<GentleButtonFeedback> createState() => _GentleButtonFeedbackState();
}

class _GentleButtonFeedbackState extends State<GentleButtonFeedback>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 100)); // Very fast for feedback
    _scaleAnimation = Tween<double>(begin: 1.0, end: widget.pressedScale).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    _controller.forward();
  }

  void _onTapUp(TapUpDetails details) {
    _controller.reverse();
    widget.onTap();
  }

  void _onTapCancel() {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: widget.child,
      ),
    );
  }
}
