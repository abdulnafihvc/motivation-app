import 'package:flutter/material.dart';
import '../../domain/entities/motivation_item.dart';
import '../../../../core/utils/animation_utils.dart';

class MotivationFeedItem extends StatefulWidget {
  final MotivationItem item;

  const MotivationFeedItem({super.key, required this.item});

  @override
  State<MotivationFeedItem> createState() => _MotivationFeedItemState();
}

class _MotivationFeedItemState extends State<MotivationFeedItem> with SingleTickerProviderStateMixin {
  bool _isBookmarked = false;
  late AnimationController _bookmarkController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _bookmarkController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 300));
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.3), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.3, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(parent: _bookmarkController, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _bookmarkController.dispose();
    super.dispose();
  }

  void _toggleBookmark() {
    setState(() {
      _isBookmarked = !_isBookmarked;
    });
    if (_isBookmarked) {
      _bookmarkController.forward(from: 0.0);
      _showFeedback("Saved for later");
    }
  }

  void _reportItem() {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Dismiss",
      transitionDuration: AnimationConstants.durationMedium,
      pageBuilder: (ctx, anim1, anim2) => Container(),
      transitionBuilder: (ctx, anim1, anim2, child) {
        final curvedValue = Curves.easeOut.transform(anim1.value);
        return Transform.scale(
          scale: 0.95 + (0.05 * curvedValue),
          child: Opacity(
            opacity: curvedValue,
            child: AlertDialog(
              title: const Text("Thank You"),
              content: const Text("Thanks for helping keep this space positive."),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text("Close"),
                )
              ],
            ),
          ),
        );
      },
    );
  }

  void _showFeedback(String message) {
    // Tiny feedback text
    final overlay = Overlay.of(context);
    final overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        bottom: 120, // Approximate position above bottom bar
        left: 0,
        right: 0,
        child: IgnorePointer(
          child: Center(
            child: GentleFadeTransition(
              duration: const Duration(milliseconds: 400),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  message,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    overlay.insert(overlayEntry);
    Future.delayed(const Duration(seconds: 2), () {
      overlayEntry.remove();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.item.isImage)
            Image.network(
              widget.item.content,
              height: 200,
              fit: BoxFit.cover,
              errorBuilder: (ctx, err, stack) => Container(
                height: 200,
                color: Colors.grey[800],
                child: const Center(child: Icon(Icons.broken_image, size: 50)),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                   const Icon(Icons.format_quote, size: 40, color: Colors.grey),
                   const SizedBox(height: 12),
                   Text(
                    widget.item.content,
                    style: Theme.of(context).textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "- ${widget.item.author}",
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          
          // Action Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Share
                IconButton(
                  icon: const Icon(Icons.share, size: 20),
                  onPressed: () { 
                    // Share implementation or gentle feedback
                    _showFeedback("Sharing...");
                  },
                ),
                // Report
                 IconButton(
                  icon: const Icon(Icons.flag_outlined, size: 20),
                  onPressed: _reportItem,
                ),
                // Bookmark
                GestureDetector(
                  onTap: _toggleBookmark,
                  child: ScaleTransition(
                    scale: _scaleAnimation,
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Icon(
                        _isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                        size: 24,
                        color: _isBookmarked ? Colors.amber : null,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
