/// Data class for completion popup content
/// Contains percentage and randomly selected motivational content
class CompletionPopupData {
  final double completionPercentage;
  final String motivationalQuote;
  final String buttonText;

  CompletionPopupData({
    required this.completionPercentage,
    required this.motivationalQuote,
    required this.buttonText,
  });
}
