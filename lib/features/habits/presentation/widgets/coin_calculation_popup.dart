import 'package:flutter/material.dart';

/// Popup shown after missed habits popup to display coin calculation
class CoinCalculationPopup extends StatelessWidget {
  final double coinsEarned;
  final double coinsPunishment;
  final double finalCoins;
  final String motivationalQuote;
  final VoidCallback onStartDay;

  const CoinCalculationPopup({
    super.key,
    required this.coinsEarned,
    required this.coinsPunishment,
    required this.finalCoins,
    required this.motivationalQuote,
    required this.onStartDay,
  });

  static Future<void> show(
    BuildContext context, {
    required double coinsEarned,
    required double coinsPunishment,
    required double finalCoins,
    required String motivationalQuote,
    required VoidCallback onStartDay,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: true, // Can dismiss this one
      builder: (context) => CoinCalculationPopup(
        coinsEarned: coinsEarned,
        coinsPunishment: coinsPunishment,
        finalCoins: finalCoins,
        motivationalQuote: motivationalQuote,
        onStartDay: onStartDay,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Coin icon
            Icon(
              Icons.monetization_on,
              size: 64,
              color: Colors.amber.shade600,
            ),
            const SizedBox(height: 16),

            // Title
            Text(
              "Daily Summary",
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 20),

            // Coin calculations
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                children: [
                  // Earned
                  _buildCoinRow(
                    context,
                    'Coins Earned',
                    '+${coinsEarned.toStringAsFixed(1)}',
                    Colors.green,
                  ),
                  const Divider(height: 24),

                  // Punishment
                  if (coinsPunishment > 0) ...[
                    _buildCoinRow(
                      context,
                      'Missed Habits',
                      '-${coinsPunishment.toStringAsFixed(1)}',
                      Colors.red,
                    ),
                    const Divider(height: 24),
                  ],

                  // Final
                  _buildCoinRow(
                    context,
                    'Total Credited',
                    finalCoins >= 0
                        ? '+${finalCoins.toStringAsFixed(1)}'
                        : finalCoins.toStringAsFixed(1),
                    finalCoins >= 0 ? Colors.blue : Colors.red,
                    isBold: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Motivational quote
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.format_quote, color: Colors.blue.shade700),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      motivationalQuote,
                      style: TextStyle(
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                        color: Colors.blue.shade900,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Icon(Icons.format_quote, color: Colors.blue.shade700),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Close'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      onStartDay();
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Start the Day',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCoinRow(
    BuildContext context,
    String label,
    String value,
    Color color, {
    bool isBold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isBold ? 20 : 16,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}
