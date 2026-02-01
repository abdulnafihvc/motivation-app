import 'dart:math';

/// Generates random motivational content for completion popups
class PopupContentGenerator {
  static final _random = Random();

  static const List<String> motivationalQuotes = [
    "You have done something great today",
    "Small steps like this build consistency",
    "Every habit completed is a win",
    "You're building momentum",
    "Consistency is your superpower",
    "Keep going, you're amazing!",
    "One step closer to your goals",
    "Progress, not perfection",
    "You're unstoppable",
    "This is how champions are made",
    "Your future self will thank you",
    "Small wins add up to big victories",
    "You're creating lasting change",
    "Excellence is a habit, and you're proving it",
  ];

  static const List<String> buttonTexts = [
    "Wohoo!",
    "Let's go!",
    "Nice!",
    "Keep going!",
    "Awesome!",
    "You rock!",
    "Amazing!",
    "Fantastic!",
    "Crushing it!",
    "On fire!",
  ];

  /// Get a random motivational quote
  static String getRandomQuote() {
    return motivationalQuotes[_random.nextInt(motivationalQuotes.length)];
  }

  /// Get a random button text
  static String getRandomButtonText() {
    return buttonTexts[_random.nextInt(buttonTexts.length)];
  }
}
