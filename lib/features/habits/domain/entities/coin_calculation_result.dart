/// Detailed breakdown of coin calculation
/// Useful for debugging and showing users how Coins are calculated
class CoinCalculationResult {
  final int baseCoins;
  final int punishment;
  final int finalCoins;
  final double coinPerTask;
  final int completedCount;
  final int missedCount;
  final int totalHabits;

  CoinCalculationResult({
    required this.baseCoins,
    required this.punishment,
    required this.finalCoins,
    required this.coinPerTask,
    required this.completedCount,
    required this.missedCount,
    required this.totalHabits,
  });

  @override
  String toString() {
    return 'CoinCalculation(total: $totalHabits, completed: $completedCount, missed: $missedCount, '
        'coinPerTask: ${coinPerTask.toStringAsFixed(2)}, '
        'base: $baseCoins, punishment: $punishment, final: $finalCoins)';
  }
}
