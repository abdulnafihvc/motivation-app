/// Entity holding data for the morning flow popups
class MorningFlowData {
  final List<String> missedHabits; // List of missed habit titles
  final double coinsEarned; // Coins earned from completed habits
  final double coinsPunishment; // Punishment for missed habits
  final double finalCoins; // Net coins credited
  final String motivationalQuote;

  MorningFlowData({
    required this.missedHabits,
    required this.coinsEarned,
    required this.coinsPunishment,
    required this.finalCoins,
    required this.motivationalQuote,
  });

  /// Check if there are any missed habits
  bool get hasMissedHabits => missedHabits.isNotEmpty;
}
