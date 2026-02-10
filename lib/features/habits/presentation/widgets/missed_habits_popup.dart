import 'package:flutter/material.dart';

/// Popup shown after midnight to display yesterday's missed habits
class MissedHabitsPopup extends StatelessWidget {
  final List<String> missedHabitTitles;
  final VoidCallback onStartDay;

  const MissedHabitsPopup({
    super.key,
    required this.missedHabitTitles,
    required this.onStartDay,
  });

  static Future<void> show(
    BuildContext context, {
    required List<String> missedHabitTitles,
    required VoidCallback onStartDay,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false, // Cannot dismiss, must tap button
      builder: (context) => MissedHabitsPopup(
        missedHabitTitles: missedHabitTitles,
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
            // Sad icon
            Icon(
              Icons.sentiment_dissatisfied,
              size: 64,
              color: Colors.orange.shade400,
            ),
            const SizedBox(height: 16),

            // Title
            Text(
              "Yesterday's Missed Habits",
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),

            // Missed habits list
            Container(
              constraints: const BoxConstraints(maxHeight: 200),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.all(12),
                itemCount: missedHabitTitles.length,
                separatorBuilder: (context, index) => const Divider(),
                itemBuilder: (context, index) {
                  return Row(
                    children: [
                      Icon(
                        Icons.close,
                        size: 16,
                        color: Colors.red.shade700,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          missedHabitTitles[index],
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.red.shade900,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 24),

            // Start the Day button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  onStartDay();
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Start the Day',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
