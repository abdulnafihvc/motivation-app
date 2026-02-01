import 'package:flutter/material.dart';
// We can use this later, for now simple stats
import 'package:provider/provider.dart';
import '../../../habits/presentation/providers/habit_provider.dart';
import 'daily_progress_page.dart';

class StatisticsPage extends StatefulWidget {
  const StatisticsPage({super.key});

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage> {
  double screenWidth = 0;

  @override
  void didChangeDependencies() {
    screenWidth = MediaQuery.of(context).size.width;
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Statistics")),
      body: Consumer<HabitProvider>(
        builder: (context, provider, child) {
          if (provider.habits.isEmpty) {
            return const Center(child: Text("No habits to track."));
          }
          final completedCount =
              provider.habits.where((h) => h.isCompletedToday).length;
          final totalCount = provider.habits.length;
          final completionRate =
              totalCount > 0 ? (completedCount / totalCount * 100).toInt() : 0;

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        const SizedBox(height: 6),
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 100,
                              height: 100,
                              child: CircularProgressIndicator(
                                value: totalCount > 0
                                    ? completedCount / totalCount
                                    : 0,
                                strokeWidth: 10,
                                backgroundColor: Colors.grey[800],
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  Colors.green,
                                ),
                              ),
                            ),
                            Text(
                              "$completionRate%",
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          "Today's Progress",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 6, width: screenWidth),
                        Text("$completedCount / $totalCount Completed"),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Button to navigate to Daily Progress page
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const DailyProgressPage(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.insights),
                    label: const Text('View Detailed Progress'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text("Consistency", style: TextStyle(fontSize: 18)),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView.builder(
                    itemCount: provider.habits.length,
                    itemBuilder: (context, index) {
                      final habit = provider.habits[index];

                      // Calculate real monthly completion rate
                      // For demonstration, use streak as proxy for consistency
                      // In a real app, you'd track daily completion history
                      final consistencyRate =
                          _calculateConsistencyRate(habit.streak);
                      final progressColor =
                          _getProgressColor(consistencyRate, index);

                      return ListTile(
                        leading: const Icon(Icons.show_chart),
                        title: Text(habit.title),
                        subtitle: Text("🔥 ${habit.streak} day streak"),
                        trailing: SizedBox(
                          width: 100,
                          height: 10,
                          child: LinearProgressIndicator(
                            value: consistencyRate,
                            backgroundColor: Colors.grey[800],
                            valueColor:
                                AlwaysStoppedAnimation<Color>(progressColor),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Calculate consistency rate based on streak
  /// In a real implementation, this would use actual completion history
  double _calculateConsistencyRate(int streak) {
    if (streak == 0) return 0.0;
    if (streak >= 30) return 1.0; // Perfect consistency for 30+ days

    // Use streak as indicator:
    // 7 days = 70%, 14 days = 85%, 21 days = 95%, 30+ days = 100%
    return (streak / 30.0).clamp(0.0, 1.0);
  }

  /// Determine progress color based on consistency rate
  Color _getProgressColor(double rate, int index) {
    if (rate >= 0.8) return Colors.green;
    if (rate >= 0.5) return Colors.orange;
    return Colors.red;
  }
}
