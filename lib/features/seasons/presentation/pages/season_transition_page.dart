import 'package:flutter/material.dart';
import '../../../../core/utils/animation_utils.dart';

class SeasonTransitionPage extends StatefulWidget {
  final String seasonName;
  final String message;
  final int bonusPoints;
  final VoidCallback onContinue;

  const SeasonTransitionPage({
    super.key,
    required this.seasonName,
    required this.message,
    this.bonusPoints = 0,
    required this.onContinue,
  });

  @override
  State<SeasonTransitionPage> createState() => _SeasonTransitionPageState();
}

class _SeasonTransitionPageState extends State<SeasonTransitionPage> with SingleTickerProviderStateMixin {
  late AnimationController _gradientController;
  late Animation<double> _gradientAnimation;

  @override
  void initState() {
    super.initState();
    _gradientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10), // Very slow shift
    )..repeat(reverse: true);
    
    _gradientAnimation = CurvedAnimation(parent: _gradientController, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _gradientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _gradientAnimation,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.lerp(Colors.blue[900], Colors.purple[900], _gradientAnimation.value)!,
                  Color.lerp(Colors.purple[900], Colors.deepOrange[900], _gradientAnimation.value)!,
                ],
              ),
            ),
            child: child,
          );
        },
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GentleFadeTransition(
                  delay: const Duration(milliseconds: 500),
                  duration: const Duration(milliseconds: 800),
                  child: Text(
                    "New Season",
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: Colors.white70,
                      letterSpacing: 2,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                GentleFadeTransition(
                  delay: const Duration(milliseconds: 1000), // Sequential
                  duration: const Duration(milliseconds: 800),
                  child: Text(
                    widget.seasonName,
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                GentleFadeTransition(
                  delay: const Duration(milliseconds: 1800),
                  duration: const Duration(milliseconds: 800),
                  child: Text(
                    widget.message,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.white.withOpacity(0.9),
                      height: 1.5,
                    ),
                  ),
                ),
                if (widget.bonusPoints > 0) ...[
                  const SizedBox(height: 32),
                  GentleFadeTransition(
                    delay: const Duration(milliseconds: 2500),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: Colors.amber.withOpacity(0.5)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star, color: Colors.amber),
                          const SizedBox(width: 8),
                          Text(
                            "${widget.bonusPoints} Bonus Points",
                            style: const TextStyle(
                              color: Colors.amber,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const Spacer(),
                GentleFadeTransition(
                  delay: const Duration(milliseconds: 3500),
                  child: Center(
                    child: GentleButtonFeedback(
                      onTap: widget.onContinue,
                      child: TextButton(
                        onPressed: null, // Handled by GentleButtonFeedback
                        child: Text(
                          "Continue Journey",
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.white70,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                 const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
